# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/connect.ps1"
. "./utils/download.ps1"
. "./utils/transport-rule.ps1"

Select-Language

$ips = downloadIps

prompt -message (t "transport_rule_check_intro")
connect

checkTransportRule -ips $ips
