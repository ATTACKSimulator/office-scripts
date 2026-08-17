. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-urls.ps1"
. "./utils/safe-links.ps1"

Select-Language

prompt -message (t "safe_urls_add_intro")
connect

$landingDomains = landingDomains
$emailDomains = emailDomains
$trackingDomains = $emailDomains | ForEach-Object { "links.$_" }
addSafeUrls -urls ($landingDomains + $trackingDomains | Select-Object -Unique)
addSafeLinksExclusions -emailDomains $emailDomains -landingDomains $landingDomains

Write-Host (t "done_wait") -ForegroundColor green
