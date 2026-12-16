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

$script:GetMailboxCalls = @()
$script:JunkCalls = @()

# Exchange Online returns 1000 mailboxes unless -ResultSize says otherwise
function Get-Mailbox {
    param($ResultSize, $ErrorAction)
    $script:GetMailboxCalls += [pscustomobject]@{ ResultSize = $ResultSize }
    $all = 1..1500 | ForEach-Object { [pscustomobject]@{ Identity = "user$_@customer.example" } }
    if ($ResultSize -eq "Unlimited") { return $all }
    return $all | Select-Object -First 1000
}

function Set-MailboxJunkEmailConfiguration {
    param($Identity, $TrustedSendersAndDomains, $ErrorAction)
    $script:JunkCalls += [pscustomobject]@{ Identity = $Identity; Change = $TrustedSendersAndDomains }
}

. "$PSScriptRoot/../utils/safe-senders.ps1"

addSafeSenders -domains @("sender.example") -retire @("landing.example")

assertTrue ($script:GetMailboxCalls[0].ResultSize -eq "Unlimited") "add must ask for every mailbox, not Exchange Online's first 1000"
assertTrue ($script:JunkCalls.Count -eq 1500) "add must update every mailbox of the tenant"
$change = $script:JunkCalls[0].Change
assertTrue ($change.Add -contains "sender.example") "add must list the sender domain as a safe sender"
assertTrue (-not ($change.Add -contains "landing.example")) "a landing page domain sends no mail: it must never become a safe sender"
assertTrue ($change.Remove -contains "landing.example") "add must take out the landing page domain an earlier version made a safe sender"
assertTrue ($change.Remove -contains "*@landing.example") "add must take out both forms an earlier version added"

$script:JunkCalls = @()
addSafeSenders -domains @("sender.example")
assertTrue (-not $script:JunkCalls[0].Change.ContainsKey("Remove")) "add without domains to retire must remove nothing"

# a function that returns no domain hands over $null, not an empty array
function nothingToRetire { return @() }
$script:JunkCalls = @()
addSafeSenders -domains @("sender.example") -retire (nothingToRetire)
assertTrue (-not $script:JunkCalls[0].Change.ContainsKey("Remove")) "add must accept an empty list of domains to retire"

$script:GetMailboxCalls = @()
$script:JunkCalls = @()
removeSafeSenders -domains @("sender.example")
assertTrue ($script:GetMailboxCalls[0].ResultSize -eq "Unlimited") "remove must ask for every mailbox, not Exchange Online's first 1000"
assertTrue ($script:JunkCalls.Count -eq 1500) "remove must update every mailbox of the tenant"

Write-Host "safe sender tests passed"
