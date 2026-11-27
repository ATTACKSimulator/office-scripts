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
. "$scriptPath/utils/defender.ps1"

Select-Language

prompt -message (t "whitelist_intro")

$ips = downloadIps
$emailDomains = emailDomains
$landingDomains = landingDomains

review -emailDomains $emailDomains -landingDomains $landingDomains -ips $ips

connect

$allDomains = $emailDomains + $landingDomains | Select-Object -Unique

try {
    addAllowedSenders -domains $allDomains
    addTransportRule -ips $ips
    addSafeSenders -domains $allDomains
    # Simulation URLs are not needed: take out what an earlier version added
    removeSafeUrls -urls $landingDomains
    addDefender -ips $ips -emailDomains $emailDomains -landingDomains $landingDomains

    Write-Host (t "done_wait") -ForegroundColor green
} catch {
    Write-Host $_ -ForegroundColor red
    # show the file path and line number where the error occurred
    Write-Host $_.InvocationInfo.PositionMessage -ForegroundColor red
    Write-Host (t "error_occurred") -ForegroundColor red
}
