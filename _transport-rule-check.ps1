. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/connect.ps1"
. "./utils/transport-rule.ps1"

Select-Language

prompt -message (t "transport_rule_check_intro")
connect

checkTransportRule
