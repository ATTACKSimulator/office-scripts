# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/connect.ps1"
. "./utils/transport-rule.ps1"

Select-Language

prompt -message (t "transport_rule_remove_intro")
connect

removeTransportRule
