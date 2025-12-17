function connect {
    # check if the module is already installed
    if (-not (Get-Module -Name ExchangeOnlineManagement -ListAvailable)) {
        Write-Host (t "module_not_installed") -ForegroundColor yellow
        $response = Read-Host (t "install_module_prompt")
        if ($response -eq 'Y' -or $response -eq 'y') {
            Install-Module -Name ExchangeOnlineManagement -Scope CurrentUser -AllowClobber
        } else {
            throw (t "module_required")
        }
    }

    Import-Module ExchangeOnlineManagement

    Connect-ExchangeOnline
}