function getSafeLinksExclusionUrls {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    $landingUrls = $landingDomains | ForEach-Object {
        $domain = $_.Trim().ToLowerInvariant()
        if ($domain) {
            "$domain/*"
            "*.$domain/*"
        }
    }
    $trackingUrls = $emailDomains | ForEach-Object {
        $domain = $_.Trim().ToLowerInvariant()
        if ($domain) {
            "links.$domain/*"
        }
    }

    return @($landingUrls + $trackingUrls | Where-Object { $_ } | Select-Object -Unique)
}

function getCustomSafeLinksPolicies {
    $presetNames = @(
        "Built-in protection (Microsoft)",
        "Standard Preset Security Policy",
        "Strict Preset Security Policy"
    )

    $policies = @(Get-SafeLinksPolicy)
    $presets = @($policies | Where-Object { $_.Name -in $presetNames })
    if ($presets.Count -gt 0) {
        Write-Host (t "safe_links_preset_warning" ($presets.Name -join ", ")) -ForegroundColor Yellow
    }

    return @($policies | Where-Object { $_.Name -notin $presetNames })
}

function addSafeLinksExclusions {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    $urls = getSafeLinksExclusionUrls -emailDomains $emailDomains -landingDomains $landingDomains
    $policies = getCustomSafeLinksPolicies
    if ($policies.Count -eq 0) {
        Write-Host (t "safe_links_no_custom_policy") -ForegroundColor Yellow
        return
    }

    foreach ($policy in $policies) {
        $existing = @($policy.DoNotRewriteUrls)
        $missing = @($urls | Where-Object { $_ -notin $existing })
        if ($missing.Count -eq 0) {
            Write-Host (t "safe_links_policy_current" $policy.Name) -ForegroundColor Green
            continue
        }

        Set-SafeLinksPolicy -Identity $policy.Identity -DoNotRewriteUrls @{Add=$missing} -ErrorAction Stop
        Write-Host (t "safe_links_policy_updated" @($policy.Name, $missing.Count)) -ForegroundColor Green
    }
}

function removeSafeLinksExclusions {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    $urls = getSafeLinksExclusionUrls -emailDomains $emailDomains -landingDomains $landingDomains
    foreach ($policy in (getCustomSafeLinksPolicies)) {
        $existing = @($policy.DoNotRewriteUrls)
        $owned = @($urls | Where-Object { $_ -in $existing })
        if ($owned.Count -eq 0) {
            continue
        }

        Set-SafeLinksPolicy -Identity $policy.Identity -DoNotRewriteUrls @{Remove=$owned} -ErrorAction Stop
        Write-Host (t "safe_links_policy_removed" @($policy.Name, $owned.Count)) -ForegroundColor Green
    }
}

function checkSafeLinksExclusions {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    $urls = getSafeLinksExclusionUrls -emailDomains $emailDomains -landingDomains $landingDomains
    $policies = getCustomSafeLinksPolicies
    if ($policies.Count -eq 0) {
        Write-Host (t "safe_links_no_custom_policy") -ForegroundColor Yellow
        return $false
    }

    $complete = $true
    foreach ($policy in $policies) {
        $existing = @($policy.DoNotRewriteUrls)
        $missing = @($urls | Where-Object { $_ -notin $existing })
        if ($missing.Count -eq 0) {
            Write-Host (t "safe_links_policy_current" $policy.Name) -ForegroundColor Green
        } else {
            $complete = $false
            Write-Host (t "safe_links_policy_missing" @($policy.Name, ($missing -join ", "))) -ForegroundColor Red
        }
    }
    return $complete
}
