$ErrorActionPreference = "Stop"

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

function New-ExoPhishSimOverrideRule {
    param($Policy, $SenderIpRanges, $Domains)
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
assertTrue ($script:SimulationNewCalls[0].Domains[0] -eq "example.com") "add must use the actual Mailman DKIM domain"
assertTrue ($script:SimulationNewCalls[0].Domains[0] -ne "ats.example.com") "add must not use the legacy SendGrid ats prefix"

$script:Simulation = [pscustomobject]@{
    Identity = "simulation-1"
    SenderIpRanges = @("192.0.2.1", "198.51.100.9")
    Domains = @("old.example")
}
$script:SimulationSetCalls = @()
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1", "192.0.2.2")

assertTrue ($script:SimulationSetCalls.Count -eq 1) "add must update existing Advanced Delivery settings"
$update = $script:SimulationSetCalls[0]
assertTrue ($update.AddSenderIpRanges -contains "192.0.2.2") "update must add the missing IP"
assertTrue ($update.RemoveSenderIpRanges -contains "198.51.100.9") "update must remove the stale IP"
assertTrue ($update.AddDomains -contains "example.com") "update must add the actual Mailman DKIM domain"
assertTrue ($update.RemoveDomains -contains "old.example") "update must remove the stale sender domain"

$script:Simulation = [pscustomobject]@{
    Identity = "simulation-domain-only"
    SenderIpRanges = @("192.0.2.1")
    Domains = @("ats.example.com")
}
$script:SimulationSetCalls = @()
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1")

assertTrue ($script:SimulationSetCalls.Count -eq 1) "domain-only migration must update Advanced Delivery"
$domainOnlyUpdate = $script:SimulationSetCalls[0]
assertTrue ($domainOnlyUpdate.AddDomains -contains "example.com") "domain-only migration must add the Mailman DKIM domain"
assertTrue ($domainOnlyUpdate.RemoveDomains -contains "ats.example.com") "domain-only migration must remove the legacy SendGrid domain"
assertTrue (-not ($domainOnlyUpdate.BoundParameters -contains "AddSenderIpRanges")) "domain-only migration must not send an empty AddSenderIpRanges parameter"
assertTrue (-not ($domainOnlyUpdate.BoundParameters -contains "RemoveSenderIpRanges")) "domain-only migration must not send an empty RemoveSenderIpRanges parameter"

removeDefender `
    -ips @("192.0.2.1") `
    -emailDomains @("example.com") `
    -landingDomains @("landing.example")

assertTrue ($script:SimulationRemoveCalls.Count -eq 1) "remove must delete the existing Advanced Delivery rule"
assertTrue ($script:SimulationRemoveCalls[0].Identity -eq "simulation-domain-only") "remove must target the existing Advanced Delivery rule"
assertTrue (-not $script:SimulationRemoveCalls[0].Confirm) "remove must be non-interactive after the script-level confirmation"
assertTrue ($script:SimulationRemoveCalls[0].ErrorAction -eq "Stop") "remove errors must propagate instead of being reported as success"

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
assertTrue ($whitelist.Contains('utils/defender.ps1')) "whitelist must load Microsoft 365 Defender support"
assertTrue ($whitelist.Contains('addDefender')) "whitelist must apply the working Advanced Delivery configuration"
assertTrue (-not $whitelist.Contains('utils/safe-links.ps1')) "whitelist must not mutate Safe Links DoNotRewriteUrls"
assertTrue (-not $whitelist.Contains('addSafeLinksExclusions')) "whitelist must rely on Advanced Delivery instead of Safe Links exclusions"
assertTrue (-not $whitelist.Contains('defender-endpoint.ps1')) "whitelist must not load the unsupported TiIndicator integration"
assertTrue (-not $whitelist.Contains('connectDefenderEndpoint')) "whitelist must not request an unnecessary Microsoft Graph login"
assertTrue (-not $whitelist.Contains('addDefenderEndpointIndicators')) "whitelist must not call unavailable TiIndicator cmdlets"
assertTrue (-not (Test-Path "$PSScriptRoot/../utils/defender-endpoint.ps1")) "unsupported Defender for Endpoint utility must be removed"
assertTrue (-not (Test-Path "$PSScriptRoot/../_defender-endpoint-add.ps1")) "unsupported Defender for Endpoint command must be removed"

Write-Host "defender tests passed"
