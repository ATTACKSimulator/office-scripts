# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
. "$scriptPath/utils/i18n.ps1"
. "$scriptPath/utils/prompt.ps1"
. "$scriptPath/utils/download.ps1"
. "$scriptPath/utils/data.ps1"
. "$scriptPath/utils/connect.ps1"
. "$scriptPath/utils/review.ps1"
. "$scriptPath/utils/allowed-senders.ps1"
. "$scriptPath/utils/transport-rule.ps1"
. "$scriptPath/utils/safe-senders.ps1"
. "$scriptPath/utils/safe-urls.ps1"
. "$scriptPath/utils/defender.ps1"

Select-Language

prompt -message (t "whitelist_intro")

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains

# Only sender domains are allowed and safe senders; the ATTACK Simulator
# landing page domains earlier versions added there are taken back out
$retiredSenders = retiredSenderDomains -emailDomains $emailDomains

review -emailDomains $emailDomains -retiredSenders $retiredSenders -ips $ips

connect

try {
    addAllowedSenders -domains $emailDomains -retire $retiredSenders
    addTransportRule -ips $ips
    addSafeSenders -domains $emailDomains -retire $retiredSenders
    # Simulation URLs are not needed: take out what an earlier version added
    # for ATTACK Simulator's landing page domains (never for ones typed here)
    removeSafeUrls -urls (downloadLandingDomains)
    addDefender -ips $ips -emailDomains $emailDomains -landingDomains $landingDomains

    Write-Host (t "done_wait") -ForegroundColor green
} catch {
    Write-Host $_ -ForegroundColor red
    # show the file path and line number where the error occurred
    Write-Host $_.InvocationInfo.PositionMessage -ForegroundColor red
    Write-Host (t "error_occurred") -ForegroundColor red
}
