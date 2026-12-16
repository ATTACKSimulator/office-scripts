# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# Lists already downloaded in this run, by URL (see downloadListOnce)
$script:DownloadedLists = @{}

function downloadData {
    param(
        [string]$url
    )

    try {
        $response = Invoke-WebRequest -Uri $url -ErrorAction Stop
        $data = $response.Content -split "\r?\n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
        # ATTACK Simulator's lists are never empty: an empty answer is an
        # error, not a list to configure (or to compute removals from)
        if (-not $data) {
            throw (t "download_empty")
        }

        Write-Host (t "data_downloaded") -ForegroundColor Green
        return $data
    }
    catch {
        Write-Host (t "download_failed" -params @($url, $_.Exception.Message)) -ForegroundColor Red
        throw
    }
}

# The domain lists are downloaded once per run: whitelist.ps1 needs each as
# what it adds (unless custom domains are typed) and to work out which
# domains to retire from the senders (retiredSenderDomains)
function downloadListOnce {
    param(
        [string]$message,
        [string]$url
    )

    if (-not $script:DownloadedLists.ContainsKey($url)) {
        Write-Host $message
        $script:DownloadedLists[$url] = @(downloadData $url)
    }
    return $script:DownloadedLists[$url]
}

function downloadEmailDomains {
    return downloadListOnce -message (t "downloading_domains") -url "https://app.attacksimulator.com/whitelist/email-domains"
}

function downloadIps {
    Write-Host (t "downloading_ips")
    return downloadData "https://app.attacksimulator.com/whitelist/ips"
}

function downloadLandingDomains {
    return downloadListOnce -message (t "downloading_landing_domains") -url "https://app.attacksimulator.com/whitelist/landing-domains"
}

