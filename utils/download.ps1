function downloadData {
    param(
        [string]$url
    )
    
    try {
        $response = Invoke-WebRequest -Uri $url -ErrorAction Stop
        $data = $response.Content -split "\r?\n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }

        Write-Host "Data downloaded successfully." -ForegroundColor Green
        return $data
    }
    catch {
        Write-Host "Failed to download data from $url. Error: $($_.Exception.Message)" -ForegroundColor Red
        throw
    }
}

function downloadEmailDomains {
    Write-Host "Downloading the list of domains from ATTACK Simulator..."
    return downloadData "https://app.attacksimulator.com/whitelist/email-domains"
}

function downloadIps {
    Write-Host "Downloading the list of IP addresses from ATTACK Simulator..."
    return downloadData "https://app.attacksimulator.com/whitelist/ips"
}

function downloadLandingDomains {
    Write-Host "Downloading the list of landing domains from ATTACK Simulator..."
    return downloadData "https://app.attacksimulator.com/whitelist/landing-domains"
}

