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
    Write-Host (t "transport_rule_label") -ForegroundColor Blue
    Write-Host (t "safe_senders_label" @($allDomainsCount, ($allDomains -join ', '))) -ForegroundColor Blue
    Write-Host (t "safe_urls_label" @($landingDomains.Length, ($landingDomains -join ', '))) -ForegroundColor Blue
    Write-Host (t "defender_ips_label" @($ips.Length, ($ips -join ', '))) -ForegroundColor Blue
    Write-Host (t "defender_email_domains_label" @($emailDomains.Length, ($emailDomains -join ', '))) -ForegroundColor Blue
    Write-Host (t "defender_landing_domains_label" @($landingDomains.Length, ($landingDomains -join ', '))) -ForegroundColor Blue
    Write-Host (t "defender_endpoint_label" @($allDomainsCount, $ips.Length)) -ForegroundColor Blue
    Write-Host ""
    prompt -message (t "review_confirm")
}
