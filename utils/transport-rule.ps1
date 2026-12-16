# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# The rule matches our current sending IPs (downloaded from ATTACK Simulator),
# never a message header: anyone can add a header to an email. It used to
# default to a retired, shared SendGrid address, and an
# existing rule kept whatever IPs it was created with.
$script:IpRangeRegex = '^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)(?:\/(?:[0-9]|[12][0-9]|3[0-2]))?$'

function transportRuleIps {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips
    )

    $clean = @($ips | ForEach-Object { "$_".Trim() } | Where-Object { $_ } | Select-Object -Unique)
    foreach ($ip in $clean) {
        if ($ip -notmatch $script:IpRangeRegex) {
            throw (t "invalid_ip" $ip)
        }
    }
    if ($clean.Count -eq 0) {
        throw (t "invalid_ip" "")
    }
    return $clean
}

function addTransportRule {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [ValidateNotNullOrEmpty()]
        [string]$ruleName = "ATTACK Simulator",
        [ValidateRange(0, 100)]
        [string]$priority = "0",
        [ValidateSet("Enforce", "Test", "AuditAndNotify")]
        [string]$mode = "Enforce",
        [string]$comments = "Rule to handle emails from ATTACK Simulator"
    )

    $ranges = transportRuleIps -ips $ips
    try {
        $rule = Get-TransportRule -Identity $ruleName -ErrorAction SilentlyContinue
        if ($null -eq $rule) {
            Write-Host (t "creating_transport_rule" $ruleName)
            New-TransportRule -Name $ruleName `
            -SenderIpRanges $ranges `
            -SetSCL "-1" `
            -SetHeaderName "X-MS-Exchange-Organization-SkipSafeLinksProcessing" -SetHeaderValue "1" `
            -Priority $priority `
            -Mode $mode `
            -Comments $comments -ErrorAction Stop
            Write-Host (t "transport_rule_created" $ruleName) -ForegroundColor green
            return
        }

        $current = @($rule.SenderIpRanges | ForEach-Object { "$_" })
        $missing = @($ranges | Where-Object { $_ -notin $current })
        $extra = @($current | Where-Object { $_ -notin $ranges })
        if ($missing.Count -eq 0 -and $extra.Count -eq 0) {
            Write-Host (t "transport_rule_exists" $ruleName) -ForegroundColor green
            return
        }
        # only the sender IPs change: the rule's other settings stay as the customer has them
        Set-TransportRule -Identity $rule.Identity -SenderIpRanges $ranges -ErrorAction Stop
        Write-Host (t "transport_rule_updated" $ruleName) -ForegroundColor green
    }
    catch {
        throw (t "failed_create_transport_rule" @($ruleName, $_.Exception.Message))
    }
}

function checkTransportRule {
    param (
        [Parameter(Mandatory=$true)]
        [string[]]$ips,
        [ValidateNotNullOrEmpty()]
        [string]$ruleName = "ATTACK Simulator"
    )

    $ranges = transportRuleIps -ips $ips
    $rule = Get-TransportRule -Identity $ruleName -ErrorAction SilentlyContinue
    if ($null -eq $rule) {
        Write-Host (t "transport_rule_not_exist" $ruleName) -ForegroundColor red
        return
    }

    Write-Host (t "transport_rule_exists_check" $ruleName) -ForegroundColor green
    $current = @($rule.SenderIpRanges | ForEach-Object { "$_" })
    $missing = @($ranges | Where-Object { $_ -notin $current })
    $extra = @($current | Where-Object { $_ -notin $ranges })
    if ($missing.Count -gt 0) {
        Write-Host (t "transport_rule_missing_ips" $ruleName) -ForegroundColor red
        $missing | ForEach-Object { Write-Host $_ }
    }
    if ($extra.Count -gt 0) {
        Write-Host (t "transport_rule_extra_ips" $ruleName) -ForegroundColor yellow
        $extra | ForEach-Object { Write-Host $_ }
    }
    if ($missing.Count -eq 0 -and $extra.Count -eq 0) {
        Write-Host (t "transport_rule_ips_ok" $ruleName) -ForegroundColor green
    }

    # Display the transport rule details
    $rule | Format-List
}

function removeTransportRule {
    param (
        [ValidateNotNullOrEmpty()]
        [string]$ruleName = "ATTACK Simulator"
    )

    try {
        $rule = Get-TransportRule -Identity $ruleName -ErrorAction SilentlyContinue
        if ($null -eq $rule) {
            Write-Host (t "transport_rule_not_exist" $ruleName) -ForegroundColor red
        } else {
            Write-Host (t "removing_transport_rule" $ruleName)
            Remove-TransportRule -Identity $ruleName -Confirm:$false -ErrorAction Stop
            Write-Host (t "transport_rule_removed" $ruleName) -ForegroundColor green
        }
    }
    catch {
        throw (t "failed_remove_transport_rule" @($ruleName, $_.Exception.Message))
    }
}
