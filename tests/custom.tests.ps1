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

$script:Typed = [System.Collections.Generic.Queue[string]]::new()
function Read-Host {
    if ($script:Typed.Count -eq 0) {
        throw "the custom domains prompt asked again after valid input"
    }
    return $script:Typed.Dequeue()
}

# whitelist.ps1 and the allowed senders commands load both files: PowerShell
# names are case-insensitive, so a validator named like the allowed senders
# one would be replaced by it
. "$PSScriptRoot/../utils/custom.ps1"
. "$PSScriptRoot/../utils/allowed-senders.ps1"

$script:Typed.Enqueue(" one.example , two.example")
$accepted = @(customDomains -message "custom")
assertTrue (($accepted -join ",") -eq "one.example,two.example") "valid custom domains must be accepted the first time, trimmed"

$script:Typed.Enqueue("not a domain")
$script:Typed.Enqueue("one.example")
$accepted = @(customDomains -message "custom")
assertTrue (($accepted -join ",") -eq "one.example") "an invalid domain must be asked again, then the valid answer accepted"

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
$customAt = $whitelist.IndexOf("utils/data.ps1")
$allowedAt = $whitelist.IndexOf("utils/allowed-senders.ps1")
assertTrue ($customAt -ge 0 -and $allowedAt -gt $customAt) "the test must load the files in the order whitelist.ps1 does"

Write-Host "custom domain tests passed"
