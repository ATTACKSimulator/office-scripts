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

# t returns the key and the values a message shows, so a line can be read for
# the entry it names
function t {
    param([string]$key, $params)
    $values = @($params) -join " | "
    if (-not $values) {
        return $key
    }
    return "$key $values"
}

# a list as one text in a fixed order
function sortedText {
    param($values)
    return (@($values | Where-Object { $_ }) | Sort-Object) -join ","
}

# the number of entries each recorded removal took, "10,10,3"
function batchSizes {
    return (@($script:RemoveCalls | ForEach-Object { @($_.Entries).Count }) -join ",")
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
$script:RemoveCalls = @()
$script:Reads = @()

# A read Exchange cannot finish may only report an error and return nothing:
# the step would then say there is nothing to remove. Each read is recorded
# with the ErrorAction it was given.
function Get-TenantAllowBlockListItems {
    param($ListType, $ListSubType, [switch]$Allow, $ErrorAction)
    $script:Reads += [pscustomobject]@{ ErrorAction = $ErrorAction }
    return @($script:ExistingUrls | ForEach-Object { [pscustomobject]@{ Value = $_ } })
}

function New-TenantAllowBlockListItems {
    param([switch]$Allow, $ListType, $ListSubType, $Entries, [switch]$NoExpiration)
    $script:AddedUrls += $Entries
}

# Exchange removes several entries in one call (measured on a test tenant,
# 2026-12-19) and answers with each entry it removed
function Remove-TenantAllowBlockListItems {
    param($ListType, $ListSubType, $Entries, $ErrorAction)
    $script:RemoveCalls += [pscustomobject]@{
        ListType = $ListType
        ListSubType = $ListSubType
        Entries = @($Entries)
        ErrorAction = $ErrorAction
    }
    $script:RemovedUrls += $Entries
    $script:ExistingUrls = @($script:ExistingUrls | Where-Object { $_ -notin $Entries })
    return @($Entries | ForEach-Object { [pscustomobject]@{ Value = $_; Action = "Allow" } })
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

# One call per entry is one round trip to Microsoft each, and every call is
# one more chance for a passing network error: the entries go 10 to a call,
# so 23 take 3 calls (10, 10, 3)
assertTrue ((Test-Path variable:script:SafeUrlsPerCall) -and $script:SafeUrlsPerCall -eq 10) "remove must take out at most 10 entries in one call"
$landingHosts = @(1..10 | ForEach-Object { "landing$_.example" })
$ours = @($landingHosts | ForEach-Object { "$_/*"; "*.$_/*" }) + @("s3-eu-west-1.amazonaws.com/*", "*.s3-eu-west-1.amazonaws.com/*", "guardme.site/*")
$script:ExistingUrls = $ours + @("customer.example/*")
$script:RemoveCalls = @()
$shown = @(removeSafeUrls -urls $landingHosts 6>&1 | ForEach-Object { "$_" })
assertTrue ((batchSizes) -eq "10,10,3") "23 entries must take 3 calls, of 10, 10 and 3"
$wrongCalls = @($script:RemoveCalls | Where-Object { $_.ListType -ne "Url" -or $_.ListSubType -ne "AdvancedDelivery" -or $_.ErrorAction -ne "Stop" })
assertTrue ($wrongCalls.Count -eq 0) "every removal must target the Advanced Delivery URLs and stop the step when it fails"
$removed = @($script:RemoveCalls | ForEach-Object { $_.Entries })
assertTrue (($removed.Count -eq 23) -and ((sortedText $removed) -eq (sortedText $ours))) "every entry of ours must be removed exactly once"
assertTrue (($script:ExistingUrls -join ",") -eq "customer.example/*") "the customer's entry stays, alone"
$named = @($shown | Where-Object { $_ -like "removing_url *" } | ForEach-Object { $_.Substring("removing_url ".Length) })
assertTrue (($named.Count -eq 23) -and ((sortedText $named) -eq (sortedText $ours))) "remove must name each entry it removes, once"

# a list that fills its calls exactly must not end with an empty one
$landingHosts = @(1..9 | ForEach-Object { "landing$_.example" })
$script:ExistingUrls = @($landingHosts | ForEach-Object { "$_/*"; "*.$_/*" }) + @("s3-eu-west-1.amazonaws.com/*", "*.s3-eu-west-1.amazonaws.com/*")
$script:RemoveCalls = @()
$null = removeSafeUrls -urls $landingHosts 6>$null
assertTrue ((batchSizes) -eq "10,10") "20 entries must take 2 calls of 10, and no empty one"

# add, check and remove all read the list: every read stops the step when it fails
$unstopped = @($script:Reads | Where-Object { $_.ErrorAction -ne "Stop" })
assertTrue (($script:Reads.Count -gt 0) -and ($unstopped.Count -eq 0)) "every read of the Simulation URLs must stop the step when it fails (-ErrorAction Stop)"

Write-Host "safe URL tests passed"
