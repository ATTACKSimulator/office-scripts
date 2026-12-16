# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# Named apart from ValidateDomains (utils/allowed-senders.ps1): PowerShell
# names are case-insensitive, and whitelist.ps1 loads both, so the same name
# made the later one, which returns nothing, refuse every custom domain.
function customDomainsValid {
    param(
        [string[]]$domains
    )

    $valid = $true

    foreach ($domain in $domains) {
        if ($domain -notmatch '^([a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?\.)+[a-zA-Z]{2,}$') {
            $valid = $false
            Write-Host (t "invalid_domain_custom" -params @($domain)) -ForegroundColor Red
        }
    }

    return $valid
}

# Prompt to add custom domains separated by commas
function customDomains {
    param(
        [string]$message
    )

    Write-Host $message
    Write-Host (t "enter_domains_comma_separated")
    $response = Read-Host
    $response = $response -split ','

    #trim the whitespace
    $response = $response | ForEach-Object { $_.Trim() }


    # Validate the domains
    if (customDomainsValid -domains $response) {
        Write-Host (t "custom_domains_added") -ForegroundColor Green
    } else {
        Write-Host (t "please_try_again") -ForegroundColor Red
        return customDomains -message $message
    }

    return $response
}
