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

$script:ExistingUrls = @("landing.example/*", "*.landing.example/*")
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

addSafeUrls -urls @("landing.example")
assertTrue ($script:AddedUrls.Count -eq 2) "add must create the two patterns used by the original project"
assertTrue ($script:AddedUrls -contains "landing.example/*") "add must create the exact landing pattern"
assertTrue ($script:AddedUrls -contains "*.landing.example/*") "add must create the landing wildcard pattern"
assertTrue (@($script:AddedUrls | Where-Object { $_ -like "*links.*" }).Count -eq 0) "safe URLs must not synthesize branded tracking domains"

removeSafeUrls -urls @("landing.example")
assertTrue ($script:RemovedUrls.Count -eq 2) "remove must target the two original landing patterns"
assertTrue ($script:RemovedUrls -contains "landing.example/*") "remove must target the exact landing pattern"
assertTrue ($script:RemovedUrls -contains "*.landing.example/*") "remove must target the landing wildcard pattern"

Write-Host "safe URL tests passed"
