function addSafeUrls {
    param(
        [string[]]$urls
    )

    $existingUrls = Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value

    foreach ($url in $urls) {
        $firstUrl = $url + "/*"
        if ($existingUrls -contains $firstUrl) {
            Write-Host (t "url_already_exists" $firstUrl) -ForegroundColor Yellow
        } else {
            Write-Host (t "adding_url" $firstUrl)
            New-TenantAllowBlockListItems -Allow -ListType Url -ListSubType AdvancedDelivery -Entries $firstUrl -NoExpiration
        }

        $secondUrl = "*." + $url + "/*"
        if ($existingUrls -contains $secondUrl) {
            Write-Host (t "url_already_exists" $secondUrl) -ForegroundColor Yellow
        } else {
            Write-Host (t "adding_url" $secondUrl)
            New-TenantAllowBlockListItems -Allow -ListType Url -ListSubType AdvancedDelivery -Entries $secondUrl -NoExpiration
        }
    }
}

function removeSafeUrls {
    param(
        [string[]] $urls
    )

    foreach ($url in $urls) {
        $firstUrl = $url + "/*"
        Write-Host (t "removing_url" $firstUrl)
        Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $firstUrl
        $secondUrl = "*." + $url + "/*"
        Write-Host (t "removing_url" $secondUrl)
        Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $secondUrl
    }
}

function checkSafeUrls {
    param(
        [string[]] $urls
    )

    $safeUrls = Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value

    Write-Host (t "urls_in_list")
    foreach ($url in $urls) {
        $firstUrl = $url + "/*"
        $secondUrl = "*." + $url + "/*"
        if ($safeUrls -contains $firstUrl) {
            Write-Host "$firstUrl" -ForegroundColor green
        } else {
            Write-Host "$firstUrl" -ForegroundColor red
        }
        if ($safeUrls -contains $secondUrl) {
            Write-Host "$secondUrl" -ForegroundColor green
        } else {
            Write-Host "$secondUrl" -ForegroundColor red
        }
    }
}
