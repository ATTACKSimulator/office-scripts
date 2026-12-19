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

# The SendGrid addresses we sent from before our own servers. Other senders
# share them, so the allow lists that still carry them are cleaned up.
assertTrue (($script:RetiredSenderIps -join ",") -eq "168.245.96.234,159.183.233.198") "the retired sending IPs are the two old SendGrid addresses"
$retiredIps = @(retiredSenderIps -ips @("192.0.2.1"))
assertTrue (($retiredIps -join ",") -eq "168.245.96.234,159.183.233.198") "both old SendGrid addresses are retired while we do not send from them"
$retiredIps = @(retiredSenderIps -ips @(" 168.245.96.234 ", "192.0.2.1"))
assertTrue (($retiredIps -join ",") -eq "159.183.233.198") "an IP back in the current list, spaces around it or not, is no longer retired"
$retiredIps = @(retiredSenderIps -ips @("159.183.233.198", "168.245.96.234"))
assertTrue ($retiredIps.Count -eq 0) "nothing is retired when every old address is current again"

# The step runner and the retired IPs speak every language, with a place for
# each value they show
foreach ($language in @("en", "es", "ro", "el", "fr", "de")) {
    $texts = $script:Translations[$language]
    foreach ($key in @("step_failed", "steps_failed", "run_again", "retired_ips_present", "defender_retired_ips_label")) {
        assertTrue ($texts.ContainsKey($key)) "$language must translate $key"
    }
    assertTrue ($texts["step_failed"].Contains("{0}") -and $texts["step_failed"].Contains("{1}")) "$language step_failed must show the step and its error"
    assertTrue ($texts["steps_failed"].Contains("{0}")) "$language steps_failed must name the failed steps"
    assertTrue ($texts["defender_retired_ips_label"].Contains("{0}") -and $texts["defender_retired_ips_label"].Contains("{1}")) "$language defender_retired_ips_label must show the count and the IPs"
}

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

# Which commands a script runs and which parameters it passes, read from its
# syntax tree: a name in a comment or a text does not count
function scriptSyntax {
    param([string]$name)
    $tokens = $null
    $errors = $null
    $syntax = [System.Management.Automation.Language.Parser]::ParseFile("$PSScriptRoot/../$name", [ref]$tokens, [ref]$errors)
    assertTrue ($errors.Count -eq 0) "$name must parse"
    return $syntax
}

function runsCommand {
    param($syntax, [string]$command)
    $calls = $syntax.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq $command
    }, $true)
    return @($calls).Count -gt 0
}

function passesParameter {
    param($syntax, [string]$parameter)
    $uses = $syntax.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.CommandParameterAst] -and $node.ParameterName -eq $parameter
    }, $true)
    return @($uses).Count -gt 0
}

# Defender never used the landing page domains: whitelist and the Defender
# scripts asked for a list nothing reads
foreach ($script in @("whitelist.ps1", "_defender-add.ps1", "_defender-check.ps1", "_defender-remove.ps1")) {
    $syntax = scriptSyntax $script
    assertTrue (-not (runsCommand $syntax "landingDomains")) "$script must not ask for landing page domains: Defender does not use them"
    assertTrue (-not (passesParameter $syntax "landingDomains")) "$script must not pass landing page domains to Defender"
}
# the scripts that take out, or list, what earlier versions added for the
# landing page domains still ask for them
foreach ($script in @("_allowed-senders-remove.ps1", "_safe-senders-remove.ps1", "_safe-urls-add.ps1", "_safe-urls-check.ps1", "_safe-urls-remove.ps1")) {
    assertTrue (runsCommand (scriptSyntax $script) "landingDomains") "$script must still ask for the landing page domains it works on"
}

Write-Host "data prompt tests passed"
