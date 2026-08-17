. "./utils/custom.ps1"
. "./utils/download.ps1"

function emailDomains {
    # Prompt the user if they want to add custom email domains or use the default list
    Write-Host (t "custom_email_domains_prompt") -ForegroundColor Magenta

    $response = Read-Host
    if ($response -eq "y" -or $response -eq "Y") {
        $emailDomains = customDomains -message (t "enter_custom_email_domains")
    } else {
        $emailDomains = downloadEmailDomains
    }

    return $emailDomains
}

function landingDomains {
    # Prompt the user if they want to add custom landing page domains or use the default list.
    # Only an explicit Y opts in; Enter and every other response keep the default list.
    Write-Host (t "custom_landing_domains_prompt") -ForegroundColor Magenta
    $response = Read-Host

    if ($response -eq "y" -or $response -eq "Y") {
        $landingDomains = customDomains -message (t "enter_custom_landing_domains")
    } else {
        $landingDomains = downloadLandingDomains
    }

    return $landingDomains
}
