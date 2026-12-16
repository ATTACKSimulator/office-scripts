# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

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

# The Advanced Delivery domains: Microsoft matches a rule's domain against the
# message's 5321.MailFrom domain or a DKIM d= domain, and needs one domain and
# one IP to match (learn.microsoft.com, Advanced delivery, 2026-08-12).
# - Mailman signs every message first with d=<sender domain>, the From domain
#   itself (it refuses any other first key), so the sender domain always
#   matches.
# - ats.<domain> matches only Mailman's opt-in "ATS compatibility" signature
#   (d=ats.<domain>), which exists while that option is on for our tenant; it
#   is kept beside the sender domain for tenants set up that way, and for the
#   SendGrid-era rules that already list it.
# The MAIL FROM is bounce.<domain> (or a delegated return-path host) and is not
# needed once DKIM matches.
function getSimulationSenderDomains {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains
    )

    $domains = @()
    foreach ($domain in $emailDomains) {
        $clean = $domain.Trim().ToLowerInvariant()
        if (-not $clean) { continue }
        $domains += $clean
        $domains += "ats.$clean"
    }
    return @($domains | Select-Object -Unique)
}

# Advanced Delivery keeps its rule in a policy of its own, which Microsoft names
# PhishSimOverridePolicy whatever -Name says. A tenant where nobody set up Advanced
# Delivery in the portal has neither, and the rule cannot be created without
# the policy (learn.microsoft.com, Advanced delivery: New-PhishSimOverridePolicy
# first, then New-ExoPhishSimOverrideRule).
function ensurePhishSimOverridePolicy {
    if (Get-PhishSimOverridePolicy) {
        return
    }
    New-PhishSimOverridePolicy -Name PhishSimOverridePolicy -ErrorAction Stop | Out-Null
    Write-Host (t "created_phishing_simulation_policy") -ForegroundColor green
}

function addAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    $SimulationSenderDomains = getSimulationSenderDomains -emailDomains $emailDomains

    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule

    if ($existingSimulation) {
        Write-Host (t "existing_simulation_found")

        $ipsToAdd, $ipsToRemove = checkSimulationData -existing $existingSimulation.SenderIpRanges -expected $ips
        $domainsToAdd, $domainsToRemove = checkSimulationData -existing $existingSimulation.Domains -expected $SimulationSenderDomains

        # each difference is $null, one value or a list: @() counts all three,
        # also under Set-StrictMode; the values given to Exchange stay as they are
        if (@($ipsToAdd).Count -eq 0 -and @($ipsToRemove).Count -eq 0 -and @($domainsToAdd).Count -eq 0 -and @($domainsToRemove).Count -eq 0) {
            Write-Host (t "no_changes_detected") -ForegroundColor green
            return
        }

        Set-ExoPhishSimOverrideRule -Identity $existingSimulation.Identity -AddSenderIpRanges $ipsToAdd -RemoveSenderIpRanges $ipsToRemove -AddDomains $domainsToAdd -RemoveDomains $domainsToRemove
        Write-Host (t "added_ips_domains" @(@($ipsToAdd).Count, @($domainsToAdd).Count)) -ForegroundColor green
        Write-Host (t "removed_ips_domains" @(@($ipsToRemove).Count, @($domainsToRemove).Count)) -ForegroundColor green
        Write-Host (t "updated_phishing_simulation") -ForegroundColor green
    } else {
        Write-Host (t "no_simulation_found") -ForegroundColor yellow

        # the rule lives in the policy: on a new tenant, create the policy first
        ensurePhishSimOverridePolicy
        New-ExoPhishSimOverrideRule -Policy PhishSimOverridePolicy -SenderIpRanges $ips -Domains $SimulationSenderDomains -ErrorAction Stop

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
