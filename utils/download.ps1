function downloadData {
    param(
        [string]$url
    )

    try {
        $response = Invoke-WebRequest -Uri $url -ErrorAction Stop
        $data = $response.Content -split "\r?\n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }

        Write-Host (t "data_downloaded") -ForegroundColor Green
        return $data
    }
    catch {
        Write-Host (t "download_failed" -params @($url, $_.Exception.Message)) -ForegroundColor Red
        throw
    }
}

function downloadEmailDomains {
    Write-Host (t "downloading_domains")
    return downloadData "https://app.attacksimulator.com/whitelist/email-domains"
}

function downloadIps {
    Write-Host (t "downloading_ips")
    return downloadData "https://app.attacksimulator.com/whitelist/ips"
}

function downloadLandingDomains {
    Write-Host (t "downloading_landing_domains")
    return downloadData "https://app.attacksimulator.com/whitelist/landing-domains"
}

