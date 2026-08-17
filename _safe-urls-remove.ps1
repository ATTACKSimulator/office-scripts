. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-urls.ps1"

Select-Language

prompt -message (t "safe_urls_remove_intro")
connect

$landingDomains = landingDomains

removeSafeUrls -urls $landingDomains
