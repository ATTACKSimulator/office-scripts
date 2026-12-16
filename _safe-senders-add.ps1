. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-senders.ps1"

Select-Language

prompt -message (t "safe_senders_add_intro")
connect

$emailDomains = emailDomains

$retiredSenders = retiredSenderDomains -emailDomains $emailDomains -downloadedLandingDomains (downloadLandingDomains)
addSafeSenders -domains $emailDomains -retire $retiredSenders
