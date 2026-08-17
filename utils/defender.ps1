function addIpsToConnectionFilterPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    $defaultPolicy = Get-HostedConnectionFilterPolicy -Identity Default
    if ($defaultPolicy) {
        # Update the existing default policy
        Set-HostedConnectionFilterPolicy -Identity Default -IPAllowList ($defaultPolicy.IPAllowList + $ips | Select-Object -Unique)
        Write-Host (t "updated_connection_filter") -ForegroundColor green
    } else {
        throw (t "no_connection_filter")
    }
}

function removeIpsFromConnectionFilterPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    $defaultPolicy = Get-HostedConnectionFilterPolicy -Identity Default
    if ($defaultPolicy) {
        # Update the existing default policy
        Set-HostedConnectionFilterPolicy -Identity Default -IPAllowList ($defaultPolicy.IPAllowList | Where-Object { $_ -notin $ips })
        Write-Host (t "removed_ips_connection_filter") -ForegroundColor green
    } else {
        Write-Host (t "no_connection_filter") -ForegroundColor red
    }
}

function checkIpsInConnectionFilterPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    $defaultPolicy = Get-HostedConnectionFilterPolicy -Identity Default
    if ($defaultPolicy) {
        # Check if the IP addresses are added to the policy
        $missingIps = $ips | Where-Object { $_ -notin $defaultPolicy.IPAllowList }

        if ($missingIps) {
            Write-Host (t "missing_ips") -ForegroundColor yellow
            $missingIps | ForEach-Object { Write-Host $_ }
        } else {
            Write-Host (t "all_ips_added") -ForegroundColor green
        }
    } else {
        throw (t "no_connection_filter")
    }
}

function checkSimulationData {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$existing,
        [Parameter(Mandatory=$true)]
        [string[]]$expected
    )

    $toAdd = $expected | Where-Object { $_ -notin $existing }
    $toRemove = $existing | Where-Object { $_ -notin $expected }

    return $toAdd, $toRemove
}

function getSimulationSenderDomains {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains
    )

    return @($emailDomains | ForEach-Object {
        $_.Trim().ToLowerInvariant()
    } | Where-Object { $_ } | Select-Object -Unique)
}

function addAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    # Advanced Delivery must match the actual 5321.MailFrom or DKIM domain.
    # Mailman signs with the sender domain itself; the legacy ats.<domain>
    # convention belonged to the previous SendGrid setup and does not match.
    $SimulationSenderDomains = getSimulationSenderDomains -emailDomains $emailDomains

    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule

    if ($existingSimulation) {
        Write-Host (t "existing_simulation_found")

        $ipsToAdd, $ipsToRemove = checkSimulationData -existing $existingSimulation.SenderIpRanges -expected $ips
        $domainsToAdd, $domainsToRemove = checkSimulationData -existing $existingSimulation.Domains -expected $SimulationSenderDomains

        if ($ipsToAdd.Count -eq 0 -and $ipsToRemove.Count -eq 0 -and $domainsToAdd.Count -eq 0 -and $domainsToRemove.Count -eq 0) {
            Write-Host (t "no_changes_detected") -ForegroundColor green
            return
        }

        $update = @{
            Identity = $existingSimulation.Identity
            ErrorAction = "Stop"
        }
        if ($ipsToAdd.Count -gt 0) {
            $update.AddSenderIpRanges = $ipsToAdd
        }
        if ($ipsToRemove.Count -gt 0) {
            $update.RemoveSenderIpRanges = $ipsToRemove
        }
        if ($domainsToAdd.Count -gt 0) {
            $update.AddDomains = $domainsToAdd
        }
        if ($domainsToRemove.Count -gt 0) {
            $update.RemoveDomains = $domainsToRemove
        }

        Set-ExoPhishSimOverrideRule @update
        Write-Host (t "added_ips_domains" @($ipsToAdd.Count, $domainsToAdd.Count)) -ForegroundColor green
        Write-Host (t "removed_ips_domains" @($ipsToRemove.Count, $domainsToRemove.Count)) -ForegroundColor green
        Write-Host (t "updated_phishing_simulation") -ForegroundColor green
    } else {
        Write-Host (t "no_simulation_found") -ForegroundColor yellow

        # Add the new simulation configuration
        New-ExoPhishSimOverrideRule -Policy PhishSimOverridePolicy -SenderIpRanges $ips -Domains $SimulationSenderDomains

        Write-Host (t "added_phishing_simulation") -ForegroundColor green
    }
}

function removeAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule

    if ($existingSimulation) {
        Remove-ExoPhishSimOverrideRule -Identity $existingSimulation.Identity -Confirm:$false -ErrorAction Stop
        Write-Host (t "removed_phishing_simulation") -ForegroundColor green
    } else {
        Write-Host (t "no_existing_simulation") -ForegroundColor red
    }
}

function checkAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )
    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule

    if ($existingSimulation) {
        $SimulationSenderDomains = getSimulationSenderDomains -emailDomains $emailDomains
        Write-Host (t "checking_updates")

        $domainsToAdd, $domainsToRemove = checkSimulationData -existing $existingSimulation.Domains -expected $SimulationSenderDomains
        if ($domainsToAdd) {
            Write-Host (t "missing_domains_simulation") -ForegroundColor red
            $domainsToAdd | ForEach-Object { Write-Host $_ }
        } elseif ($domainsToRemove) {
            Write-Host (t "extra_domains_simulation") -ForegroundColor red
            $domainsToRemove | ForEach-Object { Write-Host $_ }
        } else {
            Write-Host (t "all_domains_up_to_date") -ForegroundColor green
        }

        $ipsToAdd, $ipsToRemove = checkSimulationData -existing $existingSimulation.SenderIpRanges -expected $ips
        if ($ipsToAdd) {
            Write-Host (t "missing_ips_simulation") -ForegroundColor red
            $ipsToAdd | ForEach-Object { Write-Host $_ }
        } elseif ($ipsToRemove) {
            Write-Host (t "extra_ips_simulation") -ForegroundColor red
            $ipsToRemove | ForEach-Object { Write-Host $_ }
        } else {
            Write-Host (t "all_ips_up_to_date") -ForegroundColor green
        }

    } else {
        throw (t "no_existing_simulation")
    }
}

function addDefender {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    Write-Host (t "adding_defender_settings")
    addIpsToConnectionFilterPolicy -ips $ips
    addAdvancedDeliverySettings -emailDomains $emailDomains -ips $ips
}

function removeDefender {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    Write-Host (t "removing_defender_settings")
    removeIpsFromConnectionFilterPolicy -ips $ips
    removeAdvancedDeliverySettings -emailDomains $emailDomains -ips $ips
}

function checkDefender {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$landingDomains
    )

    Write-Host (t "checking_defender_settings")
    checkIpsInConnectionFilterPolicy -ips $ips
    checkAdvancedDeliverySettings -emailDomains $emailDomains -ips $ips
}
