# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

$script:DomainRegex = '^([a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?\.)+[a-zA-Z]{2,}$'

function ValidateDomains {
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$domains
    )

    foreach ($domain in $domains) {
        if ($domain -notmatch $script:DomainRegex) {
            throw (t "invalid_domain" $domain)
        }
    }
}

# Adds the sender domains to the "Allowed sender domains" of the default
# inbound anti-spam policy, so mail from them skips spam filtering, and takes
# out $retire, the domains earlier versions added that must not stay.
function addAllowedSenders {
    param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$domains,
        # domains an earlier version allowed that must not stay (retiredSenderDomains)
        [string[]]$retire = @()
    )

    # a function that found nothing to retire hands over $null, not @()
    $retire = @($retire | Where-Object { $_ })
    ValidateDomains -domains ($domains + $retire)

    $defaultPolicy = Get-HostedContentFilterPolicy -Identity Default
    if ($defaultPolicy) {
        # Add and Remove in one hashtable change only those entries; every
        # other domain in the policy (the customer's own) stays as it is
        $change = @{ Add = $domains }
        if ($retire.Count -gt 0) {
            $change.Remove = $retire
        }
        Set-HostedContentFilterPolicy -Identity $defaultPolicy.Identity -AllowedSenderDomains $change -ErrorAction Stop
        Write-Host (t "updated_antispam_policy") -ForegroundColor green
    } else {
        throw (t "no_antispam_policy")
    }
}

function removeAllowedSenders {
    param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$domains
    )

    ValidateDomains -domains $domains

    $defaultPolicy = Get-HostedContentFilterPolicy -Identity Default
    if ($defaultPolicy) {
        # Remove the domains to the Allowed Senders and Domains list
        Write-Host (t "removing_domains" ($domains -join ', '))
        Set-HostedContentFilterPolicy -Identity $defaultPolicy.Identity -AllowedSenderDomains @{Remove=$domains}
    } else {
        Write-Host (t "no_antispam_policy") -ForegroundColor red
    }
}

function checkDomainsInSpecificPolicy {
    param (
        [Parameter(Mandatory=$true)]
        [object]$policy,
        [Parameter(Mandatory=$true)]
        [string[]]$domains
    )

    # Normalize the allowed sender domains (convert to lowercase)
    $normalizedAllowedDomains = $policy.AllowedSenderDomains | ForEach-Object {
        if ($_ -is [string]) {
            $_.ToLower()
        } elseif ($_.Domain) {
            $_.Domain.ToLower()
        } else {
            Write-Warning (t "unexpected_data_type")
            $_
        }
    }

    # Check if the email domains are added to the policy
    $missingDomains = $domains | Where-Object { $_ -notin $normalizedAllowedDomains }

    if ($missingDomains) {
        Write-Host (t "missing_domains_antispam") -ForegroundColor yellow
        $missingDomains | ForEach-Object { Write-Host $_ }
    } else {
        Write-Host (t "all_domains_added") -ForegroundColor green
    }
}

function checkAllowedSenders {
    param (
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$domains
    )

    ValidateDomains -domains $domains

    $defaultPolicy = Get-HostedContentFilterPolicy -Identity Default
    if ($defaultPolicy) {
        checkDomainsInSpecificPolicy -policy $defaultPolicy -domains $domains
    } else {
        throw (t "no_antispam_policy")
    }
}
