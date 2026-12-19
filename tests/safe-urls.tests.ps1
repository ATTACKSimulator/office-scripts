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

# What an earlier version left behind (the S3 region included), and an entry
# the customer added themselves.
$script:ExistingUrls = @(
    "landing.example/*",
    "*.landing.example/*",
    "s3-eu-west-1.amazonaws.com/*",
    "*.s3-eu-west-1.amazonaws.com/*",
    "customer.example/*"
)
$script:AddedUrls = @()
$script:RemovedUrls = @()

function Get-TenantAllowBlockListItems {
    param($ListType, $ListSubType, [switch]$Allow)
    return @($script:ExistingUrls | ForEach-Object { [pscustomobject]@{ Value = $_ } })
}

function New-TenantAllowBlockListItems {
    param([switch]$Allow, $ListType, $ListSubType, $Entries, [switch]$NoExpiration)
    $script:AddedUrls += $Entries
}

# Exchange answers each removal with the entry it removed
function Remove-TenantAllowBlockListItems {
    param($ListType, $ListSubType, $Entries, $ErrorAction)
    $script:RemovedUrls += $Entries
    $script:ExistingUrls = @($script:ExistingUrls | Where-Object { $_ -ne $Entries })
    return [pscustomobject]@{ Value = $Entries; Action = "Allow" }
}

. "$PSScriptRoot/../utils/data.ps1"
. "$PSScriptRoot/../utils/safe-urls.ps1"

# Simulation URLs are not needed for email simulations: nothing is added
addSafeUrls -urls @("landing.example")
assertTrue ($script:AddedUrls.Count -eq 0) "add must not create any Simulation URL"

$found = findSafeUrls -urls @("landing.example")
assertTrue ($found.Count -eq 4) "check must find the landing patterns and the legacy S3 patterns"
assertTrue (-not ($found -contains "customer.example/*")) "check must never claim a customer's own entry"

$output = @(removeSafeUrls -urls @("landing.example"))
assertTrue ($script:RemovedUrls.Count -eq 4) "remove must take out every ATTACK Simulator entry, legacy S3 included"
# Exchange's answers would print as a table in the middle of the run, and a
# caller would take them for what the step returned
assertTrue ($output.Count -eq 0) "remove must not pass Exchange's answers on as its output"
assertTrue ($script:RemovedUrls -contains "*.s3-eu-west-1.amazonaws.com/*") "remove must take out the whole-S3 wildcard an earlier version added"
assertTrue (-not ($script:RemovedUrls -contains "customer.example/*")) "remove must keep the customer's own entries"
assertTrue ($script:ExistingUrls -contains "customer.example/*") "the customer's entry stays"

$script:RemovedUrls = @()
removeSafeUrls -urls @("landing.example")
assertTrue ($script:RemovedUrls.Count -eq 0) "remove must not call Microsoft for entries that are not there"

Write-Host "safe URL tests passed"
