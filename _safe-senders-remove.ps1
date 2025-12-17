. "./utils/prompt.ps1"
. "./utils/data.ps1"
. "./utils/connect.ps1"
. "./utils/safe-senders.ps1"

prompt -message "This script will remove ATTACK Simulator domains from the safe senders list. A login prompt will appear shortly."
connect

$emailDomains = emailDomains
$landingDomains = landingDomains
removeSafeSenders -domains ($emailDomains + $landingDomains)