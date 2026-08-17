$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
. "$scriptPath/utils/i18n.ps1"
. "$scriptPath/utils/prompt.ps1"
. "$scriptPath/utils/download.ps1"
. "$scriptPath/utils/data.ps1"
. "$scriptPath/utils/connect.ps1"
. "$scriptPath/utils/review.ps1"
. "$scriptPath/utils/allowed-senders.ps1"
. "$scriptPath/utils/transport-rule.ps1"
. "$scriptPath/utils/safe-senders.ps1"
. "$scriptPath/utils/safe-urls.ps1"
. "$scriptPath/utils/safe-links.ps1"
. "$scriptPath/utils/defender.ps1"
. "$scriptPath/utils/defender-endpoint.ps1"

Select-Language

prompt -message (t "whitelist_intro")

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains

review -emailDomains $emailDomains -landingDomains $landingDomains -ips $ips

connect
connectDefenderEndpoint

$allDomains = $emailDomains + $landingDomains | Select-Object -Unique
$trackingDomains = $emailDomains | ForEach-Object { "links.$_" }
$safeUrlDomains = $landingDomains + $trackingDomains | Select-Object -Unique

try {
    addAllowedSenders -domains $allDomains
    addTransportRule
    addSafeSenders -domains $allDomains
    addSafeUrls -urls $safeUrlDomains
    addSafeLinksExclusions -emailDomains $emailDomains -landingDomains $landingDomains
    addDefender -ips $ips -emailDomains $emailDomains -landingDomains $landingDomains
    addDefenderEndpointIndicators -domains $allDomains -ips $ips

    Write-Host (t "done_wait") -ForegroundColor green
} catch {
    Write-Host $_ -ForegroundColor red
    # show the file path and line number where the error occurred
    Write-Host $_.InvocationInfo.PositionMessage -ForegroundColor red
    Write-Host (t "error_occurred") -ForegroundColor red
}
