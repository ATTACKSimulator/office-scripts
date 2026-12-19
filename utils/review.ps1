# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# Shows everything whitelist.ps1 is about to change, and asks to continue
function review {
    param (
        [string[]]$emailDomains,
        [string[]]$retiredSenders,
        [string[]]$ips,
        # the IPs we no longer send from, taken out of Defender (retiredSenderIps)
        [string[]]$retiredIps
    )

    $senders = $emailDomains -join ', '

    Write-Host (t "script_will_add") -ForegroundColor Blue
    Write-Host ""
    Write-Host (t "allowed_senders_label" @($emailDomains.Length, $senders)) -ForegroundColor Blue
    $simulationDomains = getSimulationSenderDomains -emailDomains $emailDomains

    Write-Host (t "transport_rule_label" @($ips.Length, ($ips -join ', '))) -ForegroundColor Blue
    Write-Host (t "safe_senders_label" @($emailDomains.Length, $senders)) -ForegroundColor Blue
    # the landing page domains earlier versions added as senders, taken out
    $retiredSenders = @($retiredSenders | Where-Object { $_ })
    if ($retiredSenders.Count -gt 0) {
        Write-Host (t "sender_cleanup_label" @($retiredSenders.Count, ($retiredSenders -join ', '))) -ForegroundColor Blue
    }
    Write-Host (t "safe_urls_cleanup_label") -ForegroundColor Blue
    Write-Host (t "defender_ips_label" @($ips.Length, ($ips -join ', '))) -ForegroundColor Blue
    $retiredIps = @($retiredIps | Where-Object { $_ })
    if ($retiredIps.Count -gt 0) {
        Write-Host (t "defender_retired_ips_label" @($retiredIps.Count, ($retiredIps -join ', '))) -ForegroundColor Blue
    }
    Write-Host (t "defender_email_domains_label" @($simulationDomains.Length, ($simulationDomains -join ', '))) -ForegroundColor Blue
    Write-Host ""
    prompt -message (t "review_confirm")
}
