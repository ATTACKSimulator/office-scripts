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

# Downloaded once: whitelist.ps1 needs the list as the landing page domains
# (unless custom ones are typed) and as the domains to retire from the senders
function downloadLandingDomains {
    if ($null -eq $script:DownloadedLandingDomains) {
        Write-Host (t "downloading_landing_domains")
        $script:DownloadedLandingDomains = @(downloadData "https://app.attacksimulator.com/whitelist/landing-domains")
    }
    return $script:DownloadedLandingDomains
}

