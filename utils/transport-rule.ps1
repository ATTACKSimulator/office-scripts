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
        if ($rule -eq $null) {
            Write-Host "Creating the transport rule '$ruleName'..."
            New-TransportRule -Name $ruleName `
            -SenderIpRanges $ips `
            -SetSCL "-1" `
            -SetHeaderName "X-MS-Exchange-Organization-SkipSafeLinksProcessing" -SetHeaderValue "1" `
            -Priority $priority `
            -Mode $mode `
            -Comments $comments -ErrorAction Stop
            Write-Host "The transport rule '$ruleName' has been created." -ForegroundColor green
        } else {
            Write-Host "The transport rule '$ruleName' already exists." -ForegroundColor yellow
        }
    }
    catch {
        throw "Failed to create transport rule '$ruleName': $($_.Exception.Message)"
    }
}

function checkTransportRule {
    param (
        [ValidateNotNullOrEmpty()]
        [string]$ruleName = "ATTACK Simulator"
    )

    $rule = Get-TransportRule -Identity $ruleName -ErrorAction SilentlyContinue
    if ($rule -eq $null) {
        Write-Host "The transport rule '$ruleName' does not exist." -ForegroundColor red
    } else {
        Write-Host "The transport rule '$ruleName' exists." -ForegroundColor green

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
        if ($rule -eq $null) {
            Write-Host "The transport rule '$ruleName' does not exist." -ForegroundColor red
        } else {
            Write-Host "Removing the transport rule '$ruleName'..."
            Remove-TransportRule -Identity $ruleName -Confirm:$false -ErrorAction Stop
            Write-Host "The transport rule '$ruleName' has been removed." -ForegroundColor green
        }
    }
    catch {
        throw "Failed to remove transport rule '$ruleName': $($_.Exception.Message)"
    }
}