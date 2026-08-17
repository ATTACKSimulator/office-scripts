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

$script:ExistingUrls = @("*.links.mail.example/*")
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

function Remove-TenantAllowBlockListItems {
    param($ListType, $ListSubType, $Entries)
    $script:RemovedUrls += $Entries
}

. "$PSScriptRoot/../utils/safe-urls.ps1"

$patterns = @(getSafeUrlPatterns `
    -urls @("Landing.Example", "landing.example") `
    -exactUrls @("links.mail.example"))
assertTrue ($patterns.Count -eq 3) "patterns must be normalized and unique"
assertTrue ($patterns -contains "landing.example/*") "landing page exact pattern is missing"
assertTrue ($patterns -contains "*.landing.example/*") "landing page wildcard pattern is missing"
assertTrue ($patterns -contains "links.mail.example/*") "tracking exact pattern is missing"
assertTrue ($patterns -notcontains "*.links.mail.example/*") "tracking domains must never receive a wildcard pattern"

addSafeUrls -urls @("landing.example") -exactUrls @("links.mail.example")
assertTrue ($script:AddedUrls.Count -eq 3) "add must submit the exact set of URL patterns"
assertTrue ($script:AddedUrls -notcontains "*.links.mail.example/*") "add must not submit wildcard tracking URLs"
assertTrue ($script:RemovedUrls -contains "*.links.mail.example/*") "add must clean up legacy wildcard tracking URLs"

$script:RemovedUrls = @()
removeSafeUrls -urls @("landing.example") -exactUrls @("links.mail.example")
assertTrue ($script:RemovedUrls.Count -eq 4) "remove must target current and legacy owned URL patterns"
assertTrue ($script:RemovedUrls -contains "*.links.mail.example/*") "remove must clean up legacy wildcard tracking URLs"

Write-Host "safe URL tests passed"
