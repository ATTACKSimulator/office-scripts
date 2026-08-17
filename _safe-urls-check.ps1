. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-urls.ps1"
. "./utils/safe-links.ps1"

Select-Language

prompt -message (t "safe_urls_check_intro")
connect

$landingDomains = landingDomains
$emailDomains = emailDomains
$trackingDomains = $emailDomains | ForEach-Object { "links.$_" }

checkSafeUrls -urls ($landingDomains + $trackingDomains | Select-Object -Unique)
[void](checkSafeLinksExclusions -emailDomains $emailDomains -landingDomains $landingDomains)
