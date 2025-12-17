. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/connect.ps1"
. "./utils/download.ps1"
. "./utils/transport-rule.ps1"

Select-Language

$ips = downloadIps

prompt -message (t "transport_rule_add_intro")
connect

addTransportRule -ips $ips
