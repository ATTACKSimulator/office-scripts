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
. "$scriptPath/utils/steps.ps1"

Select-Language

prompt -message (t "whitelist_intro")

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains

# Only sender domains are allowed and safe senders; the ATTACK Simulator
# landing page domains earlier versions added there are taken back out
$retiredSenders = retiredSenderDomains -emailDomains $emailDomains
# the IPs ATTACK Simulator no longer sends from come out of Microsoft Defender
$retiredIps = retiredSenderIps -ips $ips

review -emailDomains $emailDomains -retiredSenders $retiredSenders -ips $ips -retiredIps $retiredIps

connect

# Each step runs even if one before it fails; the end lists any that did not
# finish (see utils/steps.ps1)
$null = invokeSteps -steps ([ordered]@{
    (t "step_allowed_senders") = { addAllowedSenders -domains $emailDomains -retire $retiredSenders }
    (t "step_transport_rule") = { addTransportRule -ips $ips }
    (t "step_safe_senders") = { addSafeSenders -domains $emailDomains -retire $retiredSenders }
    # Simulation URLs are not needed: take out what an earlier version added
    # for ATTACK Simulator's landing page domains (never for ones typed here)
    (t "step_safe_urls") = { removeSafeUrls -urls (downloadLandingDomains) }
    (t "step_defender") = { addDefender -ips $ips -emailDomains $emailDomains -landingDomains $landingDomains -retire $retiredIps }
})
