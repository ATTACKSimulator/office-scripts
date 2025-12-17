function validateDomains {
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
    if (validateDomains -domains $response) {
        Write-Host (t "custom_domains_added") -ForegroundColor Green
    } else {
        Write-Host (t "please_try_again") -ForegroundColor Red
        return customDomains -message $message
    }

    return $response
}
