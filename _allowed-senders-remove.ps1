# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/allowed-senders.ps1"

Select-Language

prompt -message (t "allowed_senders_remove_intro")

$emailDomains = emailDomains
$landingDomains = landingDomains

connect
# @() keeps each list a list: a single domain comes back as a string, and
# string + string would join the two names into one
removeAllowedSenders -domains (@($emailDomains) + @($landingDomains))
