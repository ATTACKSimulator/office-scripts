. "./utils/i18n.ps1"
. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/download.ps1"
. "./utils/defender-endpoint.ps1"

Select-Language

prompt -message (t "defender_endpoint_check_intro")
connectDefenderEndpoint

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains

$allDomains = $emailDomains + $landingDomains | Select-Object -Unique

checkDefenderEndpointIndicators -domains $allDomains -ips $ips
