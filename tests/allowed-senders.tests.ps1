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

$script:SetCalls = @()

function Get-HostedContentFilterPolicy {
    param($Identity)
    return [pscustomobject]@{ Identity = "Default"; AllowedSenderDomains = @("landing.example", "customer-own.example") }
}

function Set-HostedContentFilterPolicy {
    param($Identity, $AllowedSenderDomains, $ErrorAction)
    $script:SetCalls += [pscustomobject]@{ Identity = $Identity; Change = $AllowedSenderDomains; ErrorAction = $ErrorAction }
}

. "$PSScriptRoot/../utils/allowed-senders.ps1"

addAllowedSenders -domains @("sender.example") -retire @("landing.example")

assertTrue ($script:SetCalls.Count -eq 1) "add must update the default anti-spam policy once"
$change = $script:SetCalls[0].Change
assertTrue ($change.Add -contains "sender.example") "add must allow the sender domain"
assertTrue (-not ($change.Add -contains "landing.example")) "a landing page domain sends no mail: it must never be an allowed sender"
assertTrue ($change.Remove -contains "landing.example") "add must take out the landing page domain an earlier version allowed"
assertTrue (-not ($change.Remove -contains "customer-own.example")) "add must never touch a domain the customer allowed"
assertTrue ($script:SetCalls[0].ErrorAction -eq "Stop") "a policy that cannot be changed must stop the step, not report success"

$script:SetCalls = @()
addAllowedSenders -domains @("sender.example")
assertTrue (-not $script:SetCalls[0].Change.ContainsKey("Remove")) "add without domains to retire must remove nothing"

# a function that returns no domain hands over $null, not an empty array
function nothingToRetire { return @() }
$script:SetCalls = @()
addAllowedSenders -domains @("sender.example") -retire (nothingToRetire)
assertTrue (-not $script:SetCalls[0].Change.ContainsKey("Remove")) "add must accept an empty list of domains to retire"

Write-Host "allowed sender tests passed"
