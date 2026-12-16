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

$script:Requests = @()

function Invoke-WebRequest {
    param($Uri, $ErrorAction)
    $script:Requests += $Uri
    $content = if ($Uri -like "*landing-domains") { "hops.to`r`n guard.bz `n`n" } elseif ($Uri -like "*ips") { " `n" } else { "securityawareness.pro`n" }
    return [pscustomobject]@{ Content = $content }
}

. "$PSScriptRoot/../utils/download.ps1"

$first = @(downloadLandingDomains)
$second = @(downloadLandingDomains)
assertTrue (($first -join ",") -eq "hops.to,guard.bz") "the list must be split by line, trimmed and without empty lines"
assertTrue (($second -join ",") -eq "hops.to,guard.bz") "a second call must return the same list"
assertTrue ($script:Requests.Count -eq 1) "the landing page domains must be downloaded once per run"

$email = @(downloadEmailDomains)
[void](downloadEmailDomains)
assertTrue (($email -join ",") -eq "securityawareness.pro") "each list must keep its own content"
assertTrue ($script:Requests.Count -eq 2) "the email domains must be downloaded once per run"

$refused = $false
try { [void](downloadIps) } catch { $refused = "$_" -eq "download_empty" }
assertTrue $refused "an empty list must stop the run, not be configured"

Write-Host "download tests passed"
