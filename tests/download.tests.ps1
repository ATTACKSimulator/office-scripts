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

$script:Requests = @()

function Invoke-WebRequest {
    param($Uri, $ErrorAction)
    $script:Requests += $Uri
    return [pscustomobject]@{ Content = "hops.to`r`n guard.bz `n`n" }
}

. "$PSScriptRoot/../utils/download.ps1"

$first = @(downloadLandingDomains)
$second = @(downloadLandingDomains)
assertTrue (($first -join ",") -eq "hops.to,guard.bz") "the list must be split by line, trimmed and without empty lines"
assertTrue (($second -join ",") -eq "hops.to,guard.bz") "a second call must return the same list"
assertTrue ($script:Requests.Count -eq 1) "the landing page domains must be downloaded once per run"

Write-Host "download tests passed"
