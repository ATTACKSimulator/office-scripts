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

function addAllowedSenders {
    param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$domains
    )

    ValidateDomains -domains $domains

    $defaultPolicy = Get-HostedContentFilterPolicy -Identity Default
    if ($defaultPolicy) {
        # Update the existing default policy
        Set-HostedContentFilterPolicy -Identity $defaultPolicy.Identity -AllowedSenderDomains @{Add=$domains}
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
