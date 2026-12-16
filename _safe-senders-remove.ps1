# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-senders.ps1"

Select-Language

prompt -message (t "safe_senders_remove_intro")
connect

$emailDomains = emailDomains
$landingDomains = landingDomains
# @() keeps each list a list: a single domain comes back as a string, and
# string + string would join the two names into one
removeSafeSenders -domains (@($emailDomains) + @($landingDomains))
