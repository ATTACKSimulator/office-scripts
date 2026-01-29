# Constant for identifying ATTACK Simulator indicators
$script:IndicatorDescription = "ATTACK Simulator Phishing Simulation - Allow"

function connectDefenderEndpoint {
    if (-not (Get-Module -Name Microsoft.Graph.Security -ListAvailable)) {
        Write-Host (t "graph_module_not_installed") -ForegroundColor yellow
        $response = Read-Host (t "install_graph_module_prompt")
        if ($response -eq 'Y' -or $response -eq 'y') {
            Install-Module -Name Microsoft.Graph.Security -Scope CurrentUser -AllowClobber
        } else {
            throw (t "graph_module_required")
        }
    }

    Import-Module Microsoft.Graph.Security

    Write-Host (t "connecting_defender_endpoint")
    Connect-MgGraph -Scopes "ThreatIndicators.ReadWrite.OwnedBy"
    Write-Host (t "connected_defender_endpoint") -ForegroundColor green
}

function getExistingIndicators {
    try {
        $indicators = Get-MgSecurityTiIndicator -All | Where-Object { $_.Description -eq $script:IndicatorDescription }
        return $indicators
    }
    catch {
        return @()
    }
}

function addDefenderEndpointIndicators {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$domains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    Write-Host (t "adding_defender_endpoint_indicators")

    $existingIndicators = getExistingIndicators
    $existingDomains = @($existingIndicators | Where-Object { $_.DomainName } | Select-Object -ExpandProperty DomainName)
    $existingUrls = @($existingIndicators | Where-Object { $_.Url } | Select-Object -ExpandProperty Url)
    $existingIps = @($existingIndicators | Where-Object { $_.NetworkIPv4 } | Select-Object -ExpandProperty NetworkIPv4)

    # Add domain indicators (as URL type for SmartScreen)
    foreach ($domain in $domains) {
        $url = $domain
        if ($existingDomains -contains $domain -or $existingUrls -contains $url) {
            Write-Host (t "indicator_exists_domain" $domain) -ForegroundColor Yellow
        } else {
            try {
                $params = @{
                    action = "allow"
                    description = $script:IndicatorDescription
                    domainName = $domain
                    expirationDateTime = (Get-Date).AddYears(5).ToString("yyyy-MM-ddTHH:mm:ssZ")
                    targetProduct = "Microsoft Defender ATP"
                    threatType = "Phishing"
                    tlpLevel = "white"
                    severity = "informational"
                }
                New-MgSecurityTiIndicator -BodyParameter $params | Out-Null
                Write-Host (t "indicator_added_domain" $domain) -ForegroundColor green
            }
            catch {
                Write-Host (t "failed_add_indicator" @($domain, $_.Exception.Message)) -ForegroundColor Red
            }
        }
    }

    # Add IP indicators
    foreach ($ip in $ips) {
        if ($existingIps -contains $ip) {
            Write-Host (t "indicator_exists_ip" $ip) -ForegroundColor Yellow
        } else {
            try {
                $params = @{
                    action = "allow"
                    description = $script:IndicatorDescription
                    networkIPv4 = $ip
                    expirationDateTime = (Get-Date).AddYears(5).ToString("yyyy-MM-ddTHH:mm:ssZ")
                    targetProduct = "Microsoft Defender ATP"
                    threatType = "Phishing"
                    tlpLevel = "white"
                    severity = "informational"
                }
                New-MgSecurityTiIndicator -BodyParameter $params | Out-Null
                Write-Host (t "indicator_added_ip" $ip) -ForegroundColor green
            }
            catch {
                Write-Host (t "failed_add_indicator" @($ip, $_.Exception.Message)) -ForegroundColor Red
            }
        }
    }
}

function removeDefenderEndpointIndicators {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$domains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    Write-Host (t "removing_defender_endpoint_indicators")

    $existingIndicators = getExistingIndicators

    if (-not $existingIndicators -or $existingIndicators.Count -eq 0) {
        Write-Host (t "no_indicators_found") -ForegroundColor Yellow
        return
    }

    foreach ($indicator in $existingIndicators) {
        $shouldRemove = $false
        $name = ""
        $type = ""

        if ($indicator.DomainName -and $domains -contains $indicator.DomainName) {
            $shouldRemove = $true
            $name = $indicator.DomainName
            $type = "domain"
        }
        elseif ($indicator.NetworkIPv4 -and $ips -contains $indicator.NetworkIPv4) {
            $shouldRemove = $true
            $name = $indicator.NetworkIPv4
            $type = "ip"
        }

        if ($shouldRemove) {
            try {
                Remove-MgSecurityTiIndicator -TiIndicatorId $indicator.Id
                if ($type -eq "domain") {
                    Write-Host (t "indicator_removed_domain" $name) -ForegroundColor green
                } else {
                    Write-Host (t "indicator_removed_ip" $name) -ForegroundColor green
                }
            }
            catch {
                Write-Host (t "failed_remove_indicator" @($name, $_.Exception.Message)) -ForegroundColor Red
            }
        }
    }
}

function checkDefenderEndpointIndicators {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$domains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    Write-Host (t "checking_defender_endpoint_indicators")

    $existingIndicators = getExistingIndicators
    $existingDomains = @($existingIndicators | Where-Object { $_.DomainName } | Select-Object -ExpandProperty DomainName)
    $existingIps = @($existingIndicators | Where-Object { $_.NetworkIPv4 } | Select-Object -ExpandProperty NetworkIPv4)

    # Check domains
    $missingDomains = $domains | Where-Object { $_ -notin $existingDomains }
    if ($missingDomains) {
        Write-Host (t "missing_indicators_domains") -ForegroundColor red
        $missingDomains | ForEach-Object { Write-Host "  $_" -ForegroundColor red }
    } else {
        Write-Host (t "all_domain_indicators_present") -ForegroundColor green
    }

    # Check IPs
    $missingIps = $ips | Where-Object { $_ -notin $existingIps }
    if ($missingIps) {
        Write-Host (t "missing_indicators_ips") -ForegroundColor red
        $missingIps | ForEach-Object { Write-Host "  $_" -ForegroundColor red }
    } else {
        Write-Host (t "all_ip_indicators_present") -ForegroundColor green
    }
}
