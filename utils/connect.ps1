function connect {
    # check if the module is already installed
    if (-not (Get-Module -Name ExchangeOnlineManagement -ListAvailable)) {
        Write-Host "The module ExchangeOnlineManagement is not installed." -ForegroundColor yellow
        $response = Read-Host "Do you want to install it now? (y/n)"
        if ($response -eq 'y') {
            Install-Module -Name ExchangeOnlineManagement -Scope CurrentUser -AllowClobber
        } else {
            throw "The ExchangeOnlineManagement module is required. Please install it manually."
        }
    }

    Import-Module ExchangeOnlineManagement

    Connect-ExchangeOnline
}