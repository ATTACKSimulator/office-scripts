# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

$ErrorActionPreference = "Stop"
# an administrator's profile may turn strict mode on: the scripts must run under it
Set-StrictMode -Version Latest

function assertTrue {
    param([bool]$condition, [string]$message)
    if (-not $condition) {
        throw $message
    }
}

function t {
    param([string]$key, $params)
    return $key
}

$script:ConnectionPolicy = [pscustomobject]@{
    Identity = "Default"
    IPAllowList = @("192.0.2.1")
}
$script:Simulation = $null
$script:ConnectionSetCalls = @()
$script:SimulationNewCalls = @()
$script:SimulationSetCalls = @()
$script:SimulationRemoveCalls = @()
$script:Policy = $null
$script:PolicyNewCalls = @()
$script:Calls = @()

function Get-HostedConnectionFilterPolicy {
    param($Identity)
    return $script:ConnectionPolicy
}

function Set-HostedConnectionFilterPolicy {
    param($Identity, $IPAllowList)
    $script:ConnectionSetCalls += [pscustomobject]@{
        Identity = $Identity
        IPAllowList = @($IPAllowList)
    }
}

function Get-ExoPhishSimOverrideRule {
    return $script:Simulation
}

# A tenant where nobody configured Advanced Delivery has no policy either
function Get-PhishSimOverridePolicy {
    param($ErrorAction)
    return $script:Policy
}

function New-PhishSimOverridePolicy {
    param($Name, $ErrorAction)
    $script:Calls += "New-PhishSimOverridePolicy"
    $script:PolicyNewCalls += [pscustomobject]@{ Name = $Name; ErrorAction = $ErrorAction }
    $script:Policy = [pscustomobject]@{ Identity = $Name }
}

function New-ExoPhishSimOverrideRule {
    param($Policy, $SenderIpRanges, $Domains, $ErrorAction)
    $script:Calls += "New-ExoPhishSimOverrideRule"
    $script:SimulationNewCalls += [pscustomobject]@{
        Policy = $Policy
        SenderIpRanges = @($SenderIpRanges)
        Domains = @($Domains)
    }
}

function Set-ExoPhishSimOverrideRule {
    param(
        $Identity,
        $AddSenderIpRanges,
        $RemoveSenderIpRanges,
        $AddDomains,
        $RemoveDomains,
        $ErrorAction
    )
    $script:SimulationSetCalls += [pscustomobject]@{
        Identity = $Identity
        AddSenderIpRanges = @($AddSenderIpRanges)
        RemoveSenderIpRanges = @($RemoveSenderIpRanges)
        AddDomains = @($AddDomains)
        RemoveDomains = @($RemoveDomains)
        BoundParameters = @($PSBoundParameters.Keys)
    }
}

function Remove-ExoPhishSimOverrideRule {
    param($Identity, [switch]$Confirm, $ErrorAction)
    $script:SimulationRemoveCalls += [pscustomobject]@{
        Identity = $Identity
        Confirm = $Confirm.IsPresent
        ErrorAction = $ErrorAction
    }
}

. "$PSScriptRoot/../utils/defender.ps1"

addDefender `
    -ips @("192.0.2.1", "192.0.2.2") `
    -emailDomains @("example.com") `
    -landingDomains @("landing.example")

assertTrue ($script:ConnectionSetCalls.Count -eq 1) "add must update the default connection policy"
assertTrue ($script:ConnectionSetCalls[0].IPAllowList.Count -eq 2) "add must preserve existing IPs and de-duplicate additions"
assertTrue ($script:SimulationNewCalls.Count -eq 1) "add must create Advanced Delivery when missing"
assertTrue ($script:SimulationNewCalls[0].Policy -eq "PhishSimOverridePolicy") "add must use the phishing simulation policy"
assertTrue ($script:PolicyNewCalls.Count -eq 1) "add must create the phishing simulation policy a new tenant lacks"
assertTrue ($script:PolicyNewCalls[0].Name -eq "PhishSimOverridePolicy") "the policy must have the name Microsoft gives it"
assertTrue ($script:PolicyNewCalls[0].ErrorAction -eq "Stop") "a policy that cannot be created must stop the step, not report success"
assertTrue (($script:Calls -join ",") -eq "New-PhishSimOverridePolicy,New-ExoPhishSimOverrideRule") "the policy must exist before its rule is created"

# a tenant that has the policy (set up in the portal, or by an earlier run) keeps it
$script:Simulation = $null
$script:PolicyNewCalls = @()
$script:SimulationNewCalls = @()
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1")
assertTrue ($script:PolicyNewCalls.Count -eq 0) "add must not create a second phishing simulation policy"
assertTrue ($script:SimulationNewCalls.Count -eq 1) "add must create the rule in the existing policy"
# Advanced Delivery matches the DKIM d= domain: Mailman signs with the sender
# domain itself, and with ats.<domain> only under its opt-in ATS compatibility
assertTrue ($script:SimulationNewCalls[0].Domains -contains "example.com") "add must list the sender domain, the d= of Mailman's DKIM signature"
assertTrue ($script:SimulationNewCalls[0].Domains -contains "ats.example.com") "add must keep ats.<domain> for Mailman's ATS signature"
assertTrue ($script:SimulationNewCalls[0].Domains.Count -eq 2) "add must list each domain once"
$mixed = getSimulationSenderDomains -emailDomains @(" Example.COM ", "example.com")
assertTrue (($mixed -join ",") -eq "example.com,ats.example.com") "simulation domains must be trimmed, lower case and unique"

$script:Simulation = [pscustomobject]@{
    Identity = "simulation-1"
    SenderIpRanges = @("192.0.2.1", "198.51.100.9")
    Domains = @("ats.old.example")
}
$script:SimulationSetCalls = @()
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1", "192.0.2.2")

assertTrue ($script:SimulationSetCalls.Count -eq 1) "add must update existing Advanced Delivery settings"
$update = $script:SimulationSetCalls[0]
assertTrue ($update.AddSenderIpRanges -contains "192.0.2.2") "update must add the missing IP"
assertTrue ($update.RemoveSenderIpRanges -contains "198.51.100.9") "update must remove the stale IP"
assertTrue ($update.AddDomains -contains "ats.example.com") "update must add the expected simulation domain"
assertTrue ($update.AddDomains -contains "example.com") "update must add the sender domain itself"
assertTrue ($update.RemoveDomains -contains "ats.old.example") "update must remove the stale simulation domain"

removeDefender `
    -ips @("192.0.2.1") `
    -emailDomains @("example.com") `
    -landingDomains @("landing.example")

assertTrue ($script:SimulationRemoveCalls.Count -eq 1) "remove must delete the existing Advanced Delivery rule"
assertTrue ($script:SimulationRemoveCalls[0].Identity -eq "simulation-1") "remove must target the existing Advanced Delivery rule"
assertTrue (-not $script:SimulationRemoveCalls[0].Confirm) "remove must be non-interactive after the script-level confirmation"
assertTrue ($script:SimulationRemoveCalls[0].ErrorAction -eq "Stop") "remove errors must propagate instead of being reported as success"

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
assertTrue ($whitelist.Contains('utils/defender.ps1')) "whitelist must load Microsoft 365 Defender support"
assertTrue ($whitelist.Contains('addDefender')) "whitelist must apply the working Advanced Delivery configuration"
assertTrue (-not $whitelist.Contains('addSafeUrls')) "whitelist must not add Simulation URLs: they are not needed for email simulations"
assertTrue ($whitelist.Contains('removeSafeUrls')) "whitelist must remove the Simulation URLs earlier versions added"
assertTrue ($whitelist.Contains('addTransportRule -ips $ips')) "whitelist must give the transport rule the downloaded sending IPs"
assertTrue (-not $whitelist.Contains('utils/safe-links.ps1')) "whitelist must not mutate Safe Links DoNotRewriteUrls"
assertTrue (-not $whitelist.Contains('addSafeLinksExclusions')) "whitelist must rely on Advanced Delivery instead of Safe Links exclusions"
assertTrue (-not $whitelist.Contains('defender-endpoint.ps1')) "whitelist must not load the unsupported TiIndicator integration"
assertTrue (-not $whitelist.Contains('connectDefenderEndpoint')) "whitelist must not request an unnecessary Microsoft Graph login"
assertTrue (-not $whitelist.Contains('addDefenderEndpointIndicators')) "whitelist must not call unavailable TiIndicator cmdlets"
assertTrue (-not (Test-Path "$PSScriptRoot/../utils/defender-endpoint.ps1")) "unsupported Defender for Endpoint utility must be removed"
assertTrue (-not (Test-Path "$PSScriptRoot/../_defender-endpoint-add.ps1")) "unsupported Defender for Endpoint command must be removed"

Write-Host "defender tests passed"
