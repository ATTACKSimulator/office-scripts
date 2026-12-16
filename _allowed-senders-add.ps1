# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/allowed-senders.ps1"

Select-Language

prompt -message (t "allowed_senders_add_intro")

$emailDomains = emailDomains

connect
# only sender domains are added; ATTACK Simulator's landing page domains that
# earlier versions added as senders are taken out (see retiredSenderDomains)
$retiredSenders = retiredSenderDomains -emailDomains $emailDomains
addAllowedSenders -domains $emailDomains -retire $retiredSenders
