$ErrorActionPreference = "Stop"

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

Write-Host "data prompt tests passed"
