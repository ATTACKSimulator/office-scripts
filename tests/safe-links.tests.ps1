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

$script:Policies = @()
$script:SetCalls = @()

function Get-SafeLinksPolicy {
    return $script:Policies
}

function Set-SafeLinksPolicy {
    param($Identity, $DoNotRewriteUrls, $ErrorAction)
    $script:SetCalls += [pscustomobject]@{
        Identity = $Identity
        Change = $DoNotRewriteUrls
    }
}

. "$PSScriptRoot/../utils/safe-links.ps1"

$urls = @(getSafeLinksExclusionUrls `
    -emailDomains @("Mail.Example", "mail.example") `
    -landingDomains @("Landing.Example"))
assertTrue ($urls.Count -eq 3) "expected unique landing, wildcard, and tracking exclusions"
assertTrue ($urls -contains "landing.example/*") "missing landing exclusion"
assertTrue ($urls -contains "*.landing.example/*") "missing wildcard landing exclusion"
assertTrue ($urls -contains "links.mail.example/*") "missing branded tracking exclusion"

$script:Policies = @(
    [pscustomobject]@{
        Name = "Built-in protection (Microsoft)"
        Identity = "builtin"
        DoNotRewriteUrls = @()
    },
    [pscustomobject]@{
        Name = "Customer Safe Links"
        Identity = "custom-1"
        DoNotRewriteUrls = @("landing.example/*", "customer-owned.example/*")
    }
)
$custom = @(getCustomSafeLinksPolicies)
assertTrue ($custom.Count -eq 1) "preset policies must not be mutated"
assertTrue ($custom[0].Identity -eq "custom-1") "the editable custom policy must remain"

$script:SetCalls = @()
addSafeLinksExclusions -emailDomains @("mail.example") -landingDomains @("landing.example")
assertTrue ($script:SetCalls.Count -eq 1) "add must update exactly one custom policy"
$added = @($script:SetCalls[0].Change.Add)
assertTrue ($added.Count -eq 2) "add must submit only missing exclusions"
assertTrue ($added -contains "*.landing.example/*") "add must include missing wildcard landing exclusion"
assertTrue ($added -contains "links.mail.example/*") "add must include branded tracking exclusion"
assertTrue ($added -notcontains "customer-owned.example/*") "add must not rewrite customer-owned entries"

$script:SetCalls = @()
removeSafeLinksExclusions -emailDomains @("mail.example") -landingDomains @("landing.example")
assertTrue ($script:SetCalls.Count -eq 1) "remove must update exactly one custom policy"
$removed = @($script:SetCalls[0].Change.Remove)
assertTrue ($removed.Count -eq 1) "remove must submit only ATTACK Simulator entries that exist"
assertTrue ($removed[0] -eq "landing.example/*") "remove selected an unexpected entry"

$complete = checkSafeLinksExclusions -emailDomains @("mail.example") -landingDomains @("landing.example")
assertTrue (-not $complete) "check must report missing exclusions"

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
assertTrue ($whitelist.Contains('utils/safe-links.ps1')) "whitelist must load Safe Links support"
assertTrue ($whitelist.Contains('addSafeLinksExclusions')) "whitelist must apply Safe Links exclusions"
assertTrue ($whitelist.Contains('links.$_')) "whitelist must generate branded tracking domains"

$safeUrlsAdd = Get-Content -Raw "$PSScriptRoot/../_safe-urls-add.ps1"
$safeUrlsCheck = Get-Content -Raw "$PSScriptRoot/../_safe-urls-check.ps1"
$safeUrlsRemove = Get-Content -Raw "$PSScriptRoot/../_safe-urls-remove.ps1"
assertTrue ($safeUrlsAdd.Contains('addSafeLinksExclusions')) "safe-urls add must also apply Safe Links exclusions"
assertTrue ($safeUrlsCheck.Contains('checkSafeLinksExclusions')) "safe-urls check must also check Safe Links exclusions"
assertTrue ($safeUrlsRemove.Contains('removeSafeLinksExclusions')) "safe-urls remove must also remove Safe Links exclusions"
assertTrue (-not (Test-Path "$PSScriptRoot/../_safe-links-add.ps1")) "Safe Links must not expose a duplicate add command"
assertTrue (-not (Test-Path "$PSScriptRoot/../_safe-links-check.ps1")) "Safe Links must not expose a duplicate check command"
assertTrue (-not (Test-Path "$PSScriptRoot/../_safe-links-remove.ps1")) "Safe Links must not expose a duplicate remove command"

Write-Host "safe-links tests passed"
