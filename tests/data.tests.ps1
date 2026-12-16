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

. "$PSScriptRoot/../utils/i18n.ps1"
. "$PSScriptRoot/../utils/data.ps1"

$script:Responses = [System.Collections.Generic.Queue[string]]::new()
$script:CustomCalls = 0
$script:EmailDownloadCalls = 0
$script:LandingDownloadCalls = 0

function Read-Host {
    if ($script:Responses.Count -eq 0) {
        return ""
    }
    return $script:Responses.Dequeue()
}

function customDomains {
    param($message)
    $script:CustomCalls++
    return @("custom.example")
}

function downloadEmailDomains {
    $script:EmailDownloadCalls++
    return @("default-email.example")
}

function downloadLandingDomains {
    $script:LandingDownloadCalls++
    return @("default-landing.example")
}

$emailResult = @(emailDomains)
$landingResult = @(landingDomains)
assertTrue ($emailResult[0] -eq "default-email.example") "Enter must keep the default email domains"
assertTrue ($landingResult[0] -eq "default-landing.example") "Enter must keep the default landing page domains"
assertTrue ($script:CustomCalls -eq 0) "Enter must not start custom-domain input"
assertTrue ($script:EmailDownloadCalls -eq 1) "email defaults must be downloaded once"
assertTrue ($script:LandingDownloadCalls -eq 1) "landing page defaults must be downloaded once"

$script:Responses.Enqueue("y")
$script:Responses.Enqueue("Y")
[void](emailDomains)
[void](landingDomains)
assertTrue ($script:CustomCalls -eq 2) "only explicit y/Y must start custom-domain input"

function customDomains {
    param($message)
    return @("custom.example", "other.example", "Custom.Example")
}
$script:Responses.Enqueue("y")
$typed = @(emailDomains)
assertTrue (($typed -join ",") -eq "custom.example,other.example") "a sender domain typed twice, in any case, must reach Exchange once"

foreach ($language in @("en", "es", "ro", "el", "fr", "de")) {
    $script:CurrentLanguage = $language
    $emailPrompt = t "custom_email_domains_prompt"
    $landingPrompt = t "custom_landing_domains_prompt"
    assertTrue ($emailPrompt.EndsWith("(y/N)")) "$language email prompt must advertise No as the default"
    assertTrue ($landingPrompt.EndsWith("(y/N)")) "$language landing page prompt must advertise No as the default"
}

$script:CurrentLanguage = "en"
assertTrue ((t "custom_landing_domains_prompt").Contains("landing page domains")) "English must use landing page domains"
$script:CurrentLanguage = "ro"
assertTrue ((t "custom_landing_domains_prompt").Contains("pagini de destinatie")) "Romanian must use landing page terminology"

# Landing page domains are where links lead, never who sends: earlier versions
# made them allowed senders and safe senders, and those that are not also
# sender domains are taken back out
function downloadEmailDomains { return @("Default-Send.example") }
function downloadLandingDomains { return @("landing.example", " both.example ", "LANDING.example", "default-send.example") }
$retired = @(retiredSenderDomains -emailDomains @("custom-send.example", "Both.example"))
assertTrue (($retired -join ",") -eq "landing.example,s3-eu-west-1.amazonaws.com,guardme.site") "ATTACK Simulator's landing page domains are retired, trimmed, lower case and once, with the retired hosts"
assertTrue (-not ($retired -contains "both.example")) "a sender domain being added is never retired"
assertTrue (-not ($retired -contains "default-send.example")) "an ATTACK Simulator sender domain stays a sender when custom ones are added"
$retired = @(retiredSenderDomains -emailDomains @("guardme.site"))
assertTrue (-not ($retired -contains "guardme.site")) "a sender domain is never retired, a retired host included"
function downloadLandingDomains { return @() }
$retired = @(retiredSenderDomains -emailDomains @("custom-send.example"))
assertTrue (($retired -join ",") -eq "s3-eu-west-1.amazonaws.com,guardme.site") "the retired hosts are retired even when the landing page list is empty"

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
assertTrue (-not $whitelist.Contains('$emailDomains + $landingDomains')) "whitelist must not make landing page domains allowed or safe senders"
assertTrue ($whitelist.Contains('addAllowedSenders -domains $emailDomains -retire $retiredSenders')) "whitelist must allow the sender domains and retire the landing page ones"
assertTrue ($whitelist.Contains('addSafeSenders -domains $emailDomains -retire $retiredSenders')) "whitelist must make the sender domains safe and retire the landing page ones"
$retireFromDownload = 'retiredSenderDomains -emailDomains $emailDomains'
assertTrue ($whitelist.Contains('removeSafeUrls -urls (downloadLandingDomains)')) "whitelist must clean up Simulation URLs only for ATTACK Simulator's landing page domains"
foreach ($script in @("_allowed-senders-remove.ps1", "_safe-senders-remove.ps1")) {
    $text = Get-Content -Raw "$PSScriptRoot/../$script"
    assertTrue ($text.Contains('-domains (@($emailDomains) + @($landingDomains))')) "$script must join the two lists, not two single domain names"
}
assertTrue ($whitelist.Contains($retireFromDownload)) "whitelist must retire only ATTACK Simulator's landing page domains, never ones the customer typed"
foreach ($script in @("_allowed-senders-add.ps1", "_safe-senders-add.ps1")) {
    $text = Get-Content -Raw "$PSScriptRoot/../$script"
    assertTrue (-not $text.Contains('$landingDomains')) "$script must not ask for landing page domains: none become senders"
    assertTrue ($text.Contains($retireFromDownload)) "$script must retire only ATTACK Simulator's landing page domains"
    assertTrue ($text.Contains('-retire $retiredSenders')) "$script must retire the landing page domains earlier versions added"
}
$check = Get-Content -Raw "$PSScriptRoot/../_allowed-senders-check.ps1"
assertTrue ($check.Contains('checkAllowedSenders -domains $emailDomains')) "the check must look for the sender domains only, the ones add sets"

Write-Host "data prompt tests passed"
