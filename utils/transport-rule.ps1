function addTransportRule {
    param (
        [ValidateNotNullOrEmpty()]
        [string]$ruleName = "ATTACK Simulator",
        [ValidatePattern('^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)(?:\/\d{1,2})?(?:,\s*(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)(?:\/\d{1,2})?)*$')]
        [string]$ips = "168.245.96.234",
        [ValidateRange(0, 100)]
        [string]$priority = "0",
        [ValidateSet("Enforce", "Test", "AuditAndNotify")]
        [string]$mode = "Enforce",
        [string]$comments = "Rule to handle emails from ATTACK Simulator"
    )

    try {
        $rule = Get-TransportRule -Identity $ruleName -ErrorAction SilentlyContinue
        if ($null -eq $rule) {
            Write-Host (t "creating_transport_rule" $ruleName)
            New-TransportRule -Name $ruleName `
            -SenderIpRanges $ips `
            -SetSCL "-1" `
            -SetHeaderName "X-MS-Exchange-Organization-SkipSafeLinksProcessing" -SetHeaderValue "1" `
            -Priority $priority `
            -Mode $mode `
            -Comments $comments -ErrorAction Stop
            Write-Host (t "transport_rule_created" $ruleName) -ForegroundColor green
        } else {
            Write-Host (t "transport_rule_exists" $ruleName) -ForegroundColor yellow
        }
    }
    catch {
        throw (t "failed_create_transport_rule" @($ruleName, $_.Exception.Message))
    }
}

function checkTransportRule {
    param (
        [ValidateNotNullOrEmpty()]
        [string]$ruleName = "ATTACK Simulator"
    )

    $rule = Get-TransportRule -Identity $ruleName -ErrorAction SilentlyContinue
    if ($null -eq $rule) {
        Write-Host (t "transport_rule_not_exist" $ruleName) -ForegroundColor red
    } else {
        Write-Host (t "transport_rule_exists_check" $ruleName) -ForegroundColor green

        # Display the transport rule details
        $rule | Format-List
    }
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
