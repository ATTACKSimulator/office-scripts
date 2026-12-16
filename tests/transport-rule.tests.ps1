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

$script:Rule = $null
$script:NewCalls = @()
$script:SetCalls = @()

function Get-TransportRule {
    param($Identity, $ErrorAction)
    return $script:Rule
}

function New-TransportRule {
    param($Name, $SenderIpRanges, $SetSCL, $SetHeaderName, $SetHeaderValue, $Priority, $Mode, $Comments, $ErrorAction)
    $script:NewCalls += [pscustomobject]@{ Name = $Name; SenderIpRanges = @($SenderIpRanges); SetSCL = $SetSCL }
}

function Set-TransportRule {
    param($Identity, $SenderIpRanges, $ErrorAction)
    $script:SetCalls += [pscustomobject]@{ Identity = $Identity; SenderIpRanges = @($SenderIpRanges) }
}

. "$PSScriptRoot/../utils/transport-rule.ps1"

# The rule gets the downloaded sending IPs, never a built-in default
addTransportRule -ips @("65.109.48.233", "65.109.48.210")
assertTrue ($script:NewCalls.Count -eq 1) "add must create the rule when it is missing"
assertTrue (($script:NewCalls[0].SenderIpRanges -join ",") -eq "65.109.48.233,65.109.48.210") "the rule must match our current sending IPs"
assertTrue ($script:NewCalls[0].SetSCL -eq "-1") "the rule must bypass spam filtering"

$sources = (Get-ChildItem "$PSScriptRoot/.." -Recurse -Filter *.ps1 | Where-Object { $_.FullName -notlike "*tests*" } | ForEach-Object { Get-Content -Raw $_.FullName }) -join "`n"
assertTrue (-not $sources.Contains("168.245.96.234")) "no script may carry the retired SendGrid address"

# An existing rule with the old address is updated to the current ones
$script:Rule = [pscustomobject]@{ Identity = "ATTACK Simulator"; SenderIpRanges = @("168.245.96.234") }
addTransportRule -ips @("65.109.48.233")
assertTrue ($script:SetCalls.Count -eq 1) "add must update a rule that lists other IPs"
assertTrue (($script:SetCalls[0].SenderIpRanges -join ",") -eq "65.109.48.233") "the update must replace the stale IPs"

# An up-to-date rule is left alone
$script:Rule = [pscustomobject]@{ Identity = "ATTACK Simulator"; SenderIpRanges = @("65.109.48.233") }
$script:SetCalls = @()
addTransportRule -ips @("65.109.48.233")
assertTrue ($script:SetCalls.Count -eq 0) "add must not touch a rule that already matches"

# Bad input is refused before anything is changed
$refused = $false
try { addTransportRule -ips @("not-an-ip") } catch { $refused = $true }
assertTrue $refused "add must refuse an address that is not an IP or a range"

Write-Host "transport rule tests passed"
