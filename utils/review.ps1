function review {
    param (
        [string[]]$emailDomains,
        [string[]]$landingDomains,
        [string[]]$ips
    )

    $allDomains = $emailDomains + $landingDomains
    $allDomainsCount = $allDomains.Length

    Write-Host (t "script_will_add") -ForegroundColor Blue
    Write-Host ""
    Write-Host (t "allowed_senders_label" @($allDomainsCount, ($allDomains -join ', '))) -ForegroundColor Blue
    $simulationDomains = getSimulationSenderDomains -emailDomains $emailDomains

    Write-Host (t "transport_rule_label" @($ips.Length, ($ips -join ', '))) -ForegroundColor Blue
    Write-Host (t "safe_senders_label" @($allDomainsCount, ($allDomains -join ', '))) -ForegroundColor Blue
    Write-Host (t "safe_urls_cleanup_label") -ForegroundColor Blue
    Write-Host (t "defender_ips_label" @($ips.Length, ($ips -join ', '))) -ForegroundColor Blue
    Write-Host (t "defender_email_domains_label" @($simulationDomains.Length, ($simulationDomains -join ', '))) -ForegroundColor Blue
    Write-Host ""
    prompt -message (t "review_confirm")
}
