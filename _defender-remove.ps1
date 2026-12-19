# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/download.ps1"
. "./utils/connect.ps1"
. "./utils/defender.ps1"

Select-Language

prompt -message (t "defender_remove_intro")
connect

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains
# the IPs ATTACK Simulator no longer sends from (utils/data.ps1)
$retiredIps = retiredSenderIps -ips $ips

removeDefender -ips $ips -emailDomains $emailDomains -landingDomains $landingDomains -retire $retiredIps
