# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# A read that fails (a passing network error) stops the step: it must not look
# like "nothing there", which would make add create a second rule and remove
# report success. With no rule, Get-ExoPhishSimOverrideRule returns nothing
# and no error (measured on a test tenant, 2026-12-19).

# Exchange hands its lists back as its own value types (IP ranges, domain
# names): compare them as trimmed text
function textValues {
    param (
        $values
    )

    return @($values | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
}

# The default connection filter policy holds one IP allow list for the whole
# tenant, other vendors' and the customer's own entries included: only our
# current IPs go in and only our retired ones ($retire) come out.
function addIpsToConnectionFilterPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    $defaultPolicy = Get-HostedConnectionFilterPolicy -Identity Default -ErrorAction Stop
    if (-not $defaultPolicy) {
        throw (t "no_connection_filter")
    }

    $current = @(textValues $defaultPolicy.IPAllowList)
    $missing = @($ips | Where-Object { $_ -notin $current } | Select-Object -Unique)
    $retiredPresent = @($current | Where-Object { $_ -in $retire })
    if ($missing.Count -eq 0 -and $retiredPresent.Count -eq 0) {
        Write-Host (t "all_ips_added") -ForegroundColor green
        return
    }

    # Exchange's Add/Remove form changes only these entries, whatever else the list holds
    $change = @{}
    if ($missing.Count -gt 0) { $change.Add = $missing }
    if ($retiredPresent.Count -gt 0) { $change.Remove = $retiredPresent }
    Set-HostedConnectionFilterPolicy -Identity Default -IPAllowList $change -ErrorAction Stop
    Write-Host (t "updated_connection_filter") -ForegroundColor green
}

function removeIpsFromConnectionFilterPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    $defaultPolicy = Get-HostedConnectionFilterPolicy -Identity Default -ErrorAction Stop
    if (-not $defaultPolicy) {
        Write-Host (t "no_connection_filter") -ForegroundColor red
        return
    }

    $present = @(textValues $defaultPolicy.IPAllowList | Where-Object { $_ -in $ips })
    if ($present.Count -gt 0) {
        Set-HostedConnectionFilterPolicy -Identity Default -IPAllowList @{ Remove = $present } -ErrorAction Stop
    }
    Write-Host (t "removed_ips_connection_filter") -ForegroundColor green
}

function checkIpsInConnectionFilterPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    $defaultPolicy = Get-HostedConnectionFilterPolicy -Identity Default -ErrorAction Stop
    if (-not $defaultPolicy) {
        throw (t "no_connection_filter")
    }

    # only our own entries are judged: the rest of the list is the customer's
    $current = @(textValues $defaultPolicy.IPAllowList)
    $missing = @($ips | Where-Object { $_ -notin $current })
    $retiredPresent = @($current | Where-Object { $_ -in $retire })
    if ($missing.Count -gt 0) {
        Write-Host (t "missing_ips") -ForegroundColor yellow
        $missing | ForEach-Object { Write-Host $_ }
    }
    if ($retiredPresent.Count -gt 0) {
        Write-Host (t "retired_ips_present") -ForegroundColor yellow
        $retiredPresent | ForEach-Object { Write-Host $_ }
    }
    if ($missing.Count -eq 0 -and $retiredPresent.Count -eq 0) {
        Write-Host (t "all_ips_added") -ForegroundColor green
    }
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

# Microsoft takes at most 20 domains in one call (New-ExoPhishSimOverrideRule
# -Domains, Set-ExoPhishSimOverrideRule -AddDomains; learn.microsoft.com,
# 2026-12-19). Our sender domains with their ats.<domain> are more than that.
$script:PhishSimDomainsPerCall = 20

# What the one Advanced Delivery rule can hold in all, every vendor's entries
# together: 10 sending IPs (Exchange refuses an 11th, measured on a test
# tenant) and 50 domains (learn.microsoft.com, Advanced delivery).
$script:PhishSimMaxIps = 10
$script:PhishSimMaxDomains = 50

# Stops the step, before anything is written, when our entries do not fit in
# the rule. Exchange would refuse the call with a bare "out of range"; this
# says how full the rule is and how much of it is other vendors'.
function assertSimulationRuleFits {
    param (
        [int]$ipCount,
        [int]$domainCount,
        [int]$foreignIpCount,
        [int]$foreignDomainCount
    )

    if ($ipCount -le $script:PhishSimMaxIps -and $domainCount -le $script:PhishSimMaxDomains) {
        return
    }
    throw (t "advanced_delivery_full" @($script:PhishSimMaxIps, $script:PhishSimMaxDomains, $ipCount, $domainCount, $foreignIpCount, $foreignDomainCount))
}

# Gives the rule the domains that did not fit in the first call, 20 at a time
function addSimulationDomainsInBatches {
    param (
        [Parameter(Mandatory=$true)]
        $identity,
        [string[]]$domains
    )

    $domains = @($domains)
    for ($skip = 0; $skip -lt $domains.Count; $skip += $script:PhishSimDomainsPerCall) {
        $batch = @($domains | Select-Object -Skip $skip -First $script:PhishSimDomainsPerCall)
        Set-ExoPhishSimOverrideRule -Identity $identity -AddDomains $batch -ErrorAction Stop
    }
}

# Advanced Delivery has one rule per tenant, shared by every phishing
# simulation vendor the customer uses: only our current IPs and domains go in
# and only our retired IPs ($retire) come out. Another vendor's entries are
# never touched. Our sender domains have never changed, so no domain of ours
# is retired.
function addAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    $SimulationSenderDomains = getSimulationSenderDomains -emailDomains $emailDomains

    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule -ErrorAction Stop

    if ($existingSimulation) {
        Write-Host (t "existing_simulation_found")

        $ruleIps = @(textValues $existingSimulation.SenderIpRanges)
        $ruleDomains = @(textValues $existingSimulation.Domains)
        $ipsToAdd = @($ips | Where-Object { $_ -notin $ruleIps })
        $ipsToRemove = @($ruleIps | Where-Object { $_ -in $retire })
        $domainsToAdd = @($SimulationSenderDomains | Where-Object { $_ -notin $ruleDomains })
        $firstDomains = @($domainsToAdd | Select-Object -First $script:PhishSimDomainsPerCall)
        $laterDomains = @($domainsToAdd | Select-Object -Skip $script:PhishSimDomainsPerCall)
        assertSimulationRuleFits `
            -ipCount ($ruleIps.Count - $ipsToRemove.Count + $ipsToAdd.Count) `
            -domainCount ($ruleDomains.Count + $domainsToAdd.Count) `
            -foreignIpCount @($ruleIps | Where-Object { $_ -notin $ips -and $_ -notin $retire }).Count `
            -foreignDomainCount @($ruleDomains | Where-Object { $_ -notin $SimulationSenderDomains }).Count

        # only the lists that change are given to Exchange
        $change = @{}
        if ($ipsToAdd.Count -gt 0) { $change.AddSenderIpRanges = $ipsToAdd }
        if ($ipsToRemove.Count -gt 0) { $change.RemoveSenderIpRanges = $ipsToRemove }
        if ($firstDomains.Count -gt 0) { $change.AddDomains = $firstDomains }
        if ($change.Count -eq 0) {
            Write-Host (t "no_changes_detected") -ForegroundColor green
            return
        }

        Set-ExoPhishSimOverrideRule -Identity $existingSimulation.Identity @change -ErrorAction Stop
        addSimulationDomainsInBatches -identity $existingSimulation.Identity -domains $laterDomains
        Write-Host (t "added_ips_domains" @($ipsToAdd.Count, $domainsToAdd.Count)) -ForegroundColor green
        Write-Host (t "removed_ips_domains" @($ipsToRemove.Count, 0)) -ForegroundColor green
        Write-Host (t "updated_phishing_simulation") -ForegroundColor green
    } else {
        Write-Host (t "no_simulation_found") -ForegroundColor yellow

        assertSimulationRuleFits -ipCount @($ips).Count -domainCount $SimulationSenderDomains.Count -foreignIpCount 0 -foreignDomainCount 0
        # the rule lives in the policy: on a new tenant, create the policy first
        ensurePhishSimOverridePolicy
        $firstDomains = @($SimulationSenderDomains | Select-Object -First $script:PhishSimDomainsPerCall)
        $laterDomains = @($SimulationSenderDomains | Select-Object -Skip $script:PhishSimDomainsPerCall)
        New-ExoPhishSimOverrideRule -Policy PhishSimOverridePolicy -SenderIpRanges $ips -Domains $firstDomains -ErrorAction Stop
        if ($laterDomains.Count -gt 0) {
            # the rule just created is the tenant's only one
            addSimulationDomainsInBatches -identity (Get-ExoPhishSimOverrideRule -ErrorAction Stop).Identity -domains $laterDomains
        }

        Write-Host (t "added_phishing_simulation") -ForegroundColor green
    }
}

# Takes our entries ($ips: current and retired, and our simulation domains)
# out of the shared rule. The rule itself is deleted only when nothing else is
# left in it; another vendor's entries keep it.
function removeAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule -ErrorAction Stop
    if (-not $existingSimulation) {
        Write-Host (t "no_existing_simulation") -ForegroundColor red
        return
    }

    $SimulationSenderDomains = getSimulationSenderDomains -emailDomains $emailDomains
    $ruleIps = @(textValues $existingSimulation.SenderIpRanges)
    $ruleDomains = @(textValues $existingSimulation.Domains)
    $ipsToRemove = @($ruleIps | Where-Object { $_ -in $ips })
    $domainsToRemove = @($ruleDomains | Where-Object { $_ -in $SimulationSenderDomains })

    if ($ipsToRemove.Count -eq $ruleIps.Count -and $domainsToRemove.Count -eq $ruleDomains.Count) {
        Remove-ExoPhishSimOverrideRule -Identity $existingSimulation.Identity -Confirm:$false -ErrorAction Stop
        Write-Host (t "removed_phishing_simulation") -ForegroundColor green
        return
    }

    # Exchange refuses a rule left with no IP or no domain (measured on a test
    # tenant). Other entries that would be left without the other half cannot
    # match anything on their own: the rule is left as it is, ours included,
    # and the admin is told which entries keep it (Dan, 2026-12-19).
    if ($ipsToRemove.Count -eq $ruleIps.Count -or $domainsToRemove.Count -eq $ruleDomains.Count) {
        $others = @($ruleIps | Where-Object { $_ -notin $ipsToRemove }) + @($ruleDomains | Where-Object { $_ -notin $domainsToRemove })
        Write-Host (t "advanced_delivery_cannot_keep" ($others -join ", ")) -ForegroundColor yellow
        return
    }

    # only the lists that change are given to Exchange
    $change = @{}
    if ($ipsToRemove.Count -gt 0) { $change.RemoveSenderIpRanges = $ipsToRemove }
    if ($domainsToRemove.Count -gt 0) { $change.RemoveDomains = $domainsToRemove }
    if ($change.Count -eq 0) {
        Write-Host (t "no_changes_detected") -ForegroundColor green
        return
    }

    Set-ExoPhishSimOverrideRule -Identity $existingSimulation.Identity @change -ErrorAction Stop
    Write-Host (t "removed_ips_domains" @($ipsToRemove.Count, $domainsToRemove.Count)) -ForegroundColor green
    Write-Host (t "other_entries_kept") -ForegroundColor green
}

function checkAdvancedDeliverySettings {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    # Check if the simulation already exists
    $existingSimulation = Get-ExoPhishSimOverrideRule -ErrorAction Stop
    if (-not $existingSimulation) {
        throw (t "no_existing_simulation")
    }

    $SimulationSenderDomains = getSimulationSenderDomains -emailDomains $emailDomains
    Write-Host (t "checking_updates")

    # only our own entries are judged: the rest of the rule is other vendors'
    $ruleIps = @(textValues $existingSimulation.SenderIpRanges)
    $ruleDomains = @(textValues $existingSimulation.Domains)

    $domainsMissing = @($SimulationSenderDomains | Where-Object { $_ -notin $ruleDomains })
    if ($domainsMissing.Count -gt 0) {
        Write-Host (t "missing_domains_simulation") -ForegroundColor red
        $domainsMissing | ForEach-Object { Write-Host $_ }
    } else {
        Write-Host (t "all_domains_up_to_date") -ForegroundColor green
    }

    $ipsMissing = @($ips | Where-Object { $_ -notin $ruleIps })
    $retiredPresent = @($ruleIps | Where-Object { $_ -in $retire })
    if ($ipsMissing.Count -gt 0) {
        Write-Host (t "missing_ips_simulation") -ForegroundColor red
        $ipsMissing | ForEach-Object { Write-Host $_ }
    }
    if ($retiredPresent.Count -gt 0) {
        Write-Host (t "retired_ips_present") -ForegroundColor yellow
        $retiredPresent | ForEach-Object { Write-Host $_ }
    }
    if ($ipsMissing.Count -eq 0 -and $retiredPresent.Count -eq 0) {
        Write-Host (t "all_ips_up_to_date") -ForegroundColor green
    }
}

function addDefender {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    Write-Host (t "adding_defender_settings")
    addIpsToConnectionFilterPolicy -ips $ips -retire $retire
    addAdvancedDeliverySettings -emailDomains $emailDomains -ips $ips -retire $retire
}

function removeDefender {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    # the retired IPs are ours too: they come out with the current ones
    $ours = @($ips) + @($retire | Where-Object { $_ })

    Write-Host (t "removing_defender_settings")
    removeIpsFromConnectionFilterPolicy -ips $ours
    removeAdvancedDeliverySettings -emailDomains $emailDomains -ips $ours
}

function checkDefender {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [Parameter(Mandatory=$true)]
        [string[]]$emailDomains,
        # IPs we no longer send from (retiredSenderIps)
        [string[]]$retire = @()
    )

    Write-Host (t "checking_defender_settings")
    checkIpsInConnectionFilterPolicy -ips $ips -retire $retire
    checkAdvancedDeliverySettings -emailDomains $emailDomains -ips $ips -retire $retire
}
