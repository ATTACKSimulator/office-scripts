function getSafeUrlPatterns {
    param(
        [string[]]$urls,
        [string[]]$exactUrls = @()
    )

    $wildcardPatterns = $urls | ForEach-Object {
        $url = $_.Trim().ToLowerInvariant()
        if ($url) {
            "$url/*"
            "*.$url/*"
        }
    }
    $exactPatterns = $exactUrls | ForEach-Object {
        $url = $_.Trim().ToLowerInvariant()
        if ($url) {
            "$url/*"
        }
    }

    return @($wildcardPatterns + $exactPatterns | Where-Object { $_ } | Select-Object -Unique)
}

function getLegacyExactUrlWildcardPatterns {
    param(
        [string[]]$exactUrls = @()
    )

    return @($exactUrls | ForEach-Object {
        $url = $_.Trim().ToLowerInvariant()
        if ($url) {
            "*.$url/*"
        }
    } | Where-Object { $_ } | Select-Object -Unique)
}

function addSafeUrls {
    param(
        [string[]]$urls,
        [string[]]$exactUrls = @()
    )

    $existingUrls = Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value

    foreach ($pattern in (getSafeUrlPatterns -urls $urls -exactUrls $exactUrls)) {
        if ($existingUrls -contains $pattern) {
            Write-Host (t "url_already_exists" $pattern) -ForegroundColor Yellow
        } else {
            Write-Host (t "adding_url" $pattern)
            New-TenantAllowBlockListItems -Allow -ListType Url -ListSubType AdvancedDelivery -Entries $pattern -NoExpiration
        }
    }

    # Older script versions created wildcard entries for exact branded tracking hosts.
    # Remove only those known legacy entries; landing page wildcards remain valid.
    foreach ($legacyPattern in (getLegacyExactUrlWildcardPatterns -exactUrls $exactUrls)) {
        if ($existingUrls -contains $legacyPattern) {
            Write-Host (t "removing_url" $legacyPattern)
            Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $legacyPattern
        }
    }
}

function removeSafeUrls {
    param(
        [string[]]$urls,
        [string[]]$exactUrls = @()
    )

    $ownedPatterns = @(
        (getSafeUrlPatterns -urls $urls -exactUrls $exactUrls) +
        (getLegacyExactUrlWildcardPatterns -exactUrls $exactUrls) |
            Select-Object -Unique
    )
    foreach ($pattern in $ownedPatterns) {
        Write-Host (t "removing_url" $pattern)
        Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $pattern
    }
}

function checkSafeUrls {
    param(
        [string[]]$urls,
        [string[]]$exactUrls = @()
    )

    $safeUrls = Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value

    Write-Host (t "urls_in_list")
    foreach ($pattern in (getSafeUrlPatterns -urls $urls -exactUrls $exactUrls)) {
        if ($safeUrls -contains $pattern) {
            Write-Host "$pattern" -ForegroundColor green
        } else {
            Write-Host "$pattern" -ForegroundColor red
        }
    }
}
