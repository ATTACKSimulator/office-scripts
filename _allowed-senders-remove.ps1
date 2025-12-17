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
removeAllowedSenders -domains ($emailDomains + $landingDomains)
