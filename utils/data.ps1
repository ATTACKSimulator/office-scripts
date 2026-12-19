# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

. "$PSScriptRoot/custom.ps1"
. "$PSScriptRoot/download.ps1"

# Hosts earlier versions downloaded as landing page domains that are no longer
# in the list. What those versions added for them is still cleaned up.
$script:RetiredLandingHosts = @(
    "s3-eu-west-1.amazonaws.com",
    "guardme.site"
)

# Sending IPs ATTACK Simulator used to have. Earlier versions allowed them in
# Microsoft Defender; they are shared SendGrid addresses (no mail of ours since
# 2026-08-15, dropped from the downloaded list on 2026-10-22), so anyone sending
# from them would skip the tenant's spam filter. The scripts take them back out.
# They are kept here because nothing else remembers them: the downloaded list
# holds only the current IPs.
$script:RetiredSenderIps = @(
    "168.245.96.234",
    "159.183.233.198"
)

# Domains trimmed, lower case and each once
function normalizedDomains {
    param(
        [string[]]$domains
    )

    return @($domains |
        ForEach-Object { "$_".Trim().ToLowerInvariant() } |
        Where-Object { $_ } |
        Select-Object -Unique)
}

function emailDomains {
    # Prompt the user if they want to add custom email domains or use the default list
    Write-Host (t "custom_email_domains_prompt") -ForegroundColor Magenta

    $response = Read-Host
    if ($response -eq "y" -or $response -eq "Y") {
        $emailDomains = customDomains -message (t "enter_custom_email_domains")
    } else {
        $emailDomains = downloadEmailDomains
    }

    # each domain once: Exchange is given the list as one Add
    return normalizedDomains -domains $emailDomains
}

function landingDomains {
    # Prompt the user if they want to add custom landing page domains or use the default list.
    # Only an explicit Y opts in; Enter and every other response keep the default list.
    Write-Host (t "custom_landing_domains_prompt") -ForegroundColor Magenta
    $response = Read-Host

    if ($response -eq "y" -or $response -eq "Y") {
        $landingDomains = customDomains -message (t "enter_custom_landing_domains")
    } else {
        $landingDomains = downloadLandingDomains
    }

    return $landingDomains
}

# Landing page domains are where the links lead, never who sends. Earlier
# versions made them allowed senders and mailbox safe senders, so any message
# claiming to come from one skipped the tenant's spam filter. ATTACK
# Simulator's own (the downloaded list and the retired hosts) are taken back
# out, except a sender domain: one being added ($emailDomains, typed or not)
# or one of ATTACK Simulator's, which stays even when custom ones are added
# (securityawareness.pro is both). A domain the customer typed is never
# removed.
function retiredSenderDomains {
    param(
        [string[]]$emailDomains
    )

    $senders = normalizedDomains -domains (@($emailDomains) + (downloadEmailDomains))
    return @(normalizedDomains -domains (@(downloadLandingDomains) + $script:RetiredLandingHosts) |
        Where-Object { $_ -notin $senders })
}

# The retired sending IPs to take out, except one that is back in the current
# list ($ips): that one is ours again and stays.
function retiredSenderIps {
    param(
        [string[]]$ips
    )

    $current = @($ips | ForEach-Object { "$_".Trim() })
    return @($script:RetiredSenderIps | Where-Object { $_ -notin $current })
}
