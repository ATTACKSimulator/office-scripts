. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/download.ps1"
. "./utils/connect.ps1"
. "./utils/defender.ps1"

Select-Language

prompt -message (t "defender_add_intro")
connect

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains

addDefender -ips $ips -emailDomains $emailDomains -landingDomains $landingDomains
