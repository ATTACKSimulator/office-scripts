function addSafeUrls {
    param(
        [string[]]$urls
    )

    $existingUrls = Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value

    foreach ($url in $urls) {
        $firstUrl = $url + "/*"
        if ($existingUrls -contains $firstUrl) {
            Write-Host "$firstUrl already exists in the safe urls list." -ForegroundColor Yellow
        } else {
            Write-Host "Adding $firstUrl to the safe urls list."
            New-TenantAllowBlockListItems -Allow -ListType Url -ListSubType AdvancedDelivery -Entries $firstUrl -NoExpiration
        }

        $secondUrl = "*." + $url + "/*"
        if ($existingUrls -contains $secondUrl) {
            Write-Host "$secondUrl already exists in the safe urls list." -ForegroundColor Yellow
        } else {
            Write-Host "Adding $secondUrl to the safe urls list."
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
        Write-Host "Removing $firstUrl from the safe urls list."
        Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $firstUrl
        $secondUrl = "*." + $url + "/*"
        Write-Host "Removing $secondUrl from the safe urls list."
        Remove-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Entries $secondUrl
    }
}

function checkSafeUrls {
    param(
        [string[]] $urls
    )

    $safeUrls = Get-TenantAllowBlockListItems -ListType Url -ListSubType AdvancedDelivery -Allow | Select-Object -ExpandProperty Value

    Write-Host "The following urls are in the safe urls list:"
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