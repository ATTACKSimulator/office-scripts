# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-senders.ps1"

Select-Language

prompt -message (t "safe_senders_add_intro")
connect

$emailDomains = emailDomains

# only sender domains are added; ATTACK Simulator's landing page domains that
# earlier versions added as senders are taken out (see retiredSenderDomains)
$retiredSenders = retiredSenderDomains -emailDomains $emailDomains
addSafeSenders -domains $emailDomains -retire $retiredSenders
