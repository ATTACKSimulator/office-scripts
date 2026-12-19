# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# Simulation URLs to allow (Tenant Allow/Block List, URL entries with subtype
# AdvancedDelivery) are not needed for email simulations: Microsoft allows the
# links of an email simulation that Advanced Delivery recognises, at delivery
# and at click time. The field is for simulations in Teams or Office documents
# (learn.microsoft.com, Advanced delivery, 2026-08-12). Earlier versions of
# these scripts added every landing page domain there, s3-eu-west-1.amazonaws.com
# included, which exempted every page hosted on S3 in Ireland. The scripts now
# add nothing: they find the entries earlier versions added and remove them,
# for the current landing page domains and the retired hosts
# ($script:RetiredLandingHosts, utils/data.ps1).

function safeUrlPatterns {
    param(
        [string[]]$urls
    )

    $patterns = @()
    foreach ($url in @($urls) + $script:RetiredLandingHosts) {
        $host_ = "$url".Trim().ToLowerInvariant()
        if (-not $host_) { continue }
        $patterns += "$host_/*"
        $patterns += "*.$host_/*"
    }
    return @($patterns | Select-Object -Unique)
}

function findSafeUrls {
    param(
        [string[]]$urls
    )

    $patterns = safeUrlPatterns -urls $urls
    $existing = @(Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value)
    return @($existing | Where-Object { $_ -and $patterns -contains $_.ToLowerInvariant() })
}

function addSafeUrls {
    param(
        [string[]]$urls
    )

    # Nothing is added any more (see the top of this file): say so, and list
    # what an earlier version left behind.
    Write-Host (t "safe_urls_not_needed") -ForegroundColor green
    checkSafeUrls -urls $urls
}

function removeSafeUrls {
    param(
        [string[]]$urls
    )

    # @() keeps it a list when nothing or one entry is found (Set-StrictMode)
    $found = @(findSafeUrls -urls $urls)
    if ($found.Count -eq 0) {
        Write-Host (t "safe_urls_none_found") -ForegroundColor green
        return
    }
    foreach ($entry in $found) {
        Write-Host (t "removing_url" $entry)
        # Exchange returns the removed entry: the line above already names it
        Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $entry -ErrorAction Stop | Out-Null
    }
}

function checkSafeUrls {
    param(
        [string[]]$urls
    )

    # @() keeps it a list when nothing or one entry is found (Set-StrictMode)
    $found = @(findSafeUrls -urls $urls)
    if ($found.Count -eq 0) {
        Write-Host (t "safe_urls_none_found") -ForegroundColor green
        return
    }
    Write-Host (t "safe_urls_leftovers") -ForegroundColor yellow
    $found | ForEach-Object { Write-Host $_ }
}
