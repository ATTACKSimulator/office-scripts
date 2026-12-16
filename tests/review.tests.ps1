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
    return "$key $($params -join ' | ')"
}

$script:Confirmations = 0
function prompt {
    param($message)
    $script:Confirmations++
}

. "$PSScriptRoot/../utils/defender.ps1"
. "$PSScriptRoot/../utils/review.ps1"

# review prints the plan with Write-Host; 6>&1 captures it
$plan = (review -emailDomains @("send.example") -retiredSenders @("landing.example", "guardme.site") -ips @("192.0.2.1") 6>&1) -join "`n"
assertTrue ($plan.Contains("allowed_senders_label 1 | send.example")) "the plan must list the sender domains as allowed senders"
assertTrue ($plan.Contains("safe_senders_label 1 | send.example")) "the plan must list the sender domains as safe senders"
assertTrue ($plan.Contains("sender_cleanup_label 2 | landing.example, guardme.site")) "the plan must show the domains taken out of the senders"
assertTrue (-not $plan.Contains("landing.example, send")) "landing page domains must not be shown as senders"
assertTrue ($script:Confirmations -eq 1) "the plan must ask for confirmation"

# a function that returns no domain hands over $null, not an empty array
function nothingToRetire { return @() }
$plan = (review -emailDomains @("send.example") -retiredSenders (nothingToRetire) -ips @("192.0.2.1") 6>&1) -join "`n"
assertTrue (-not $plan.Contains("sender_cleanup_label")) "with nothing to retire the plan must not show a cleanup line"

Write-Host "review tests passed"
