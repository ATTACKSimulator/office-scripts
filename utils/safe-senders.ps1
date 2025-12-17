function Add-AtPrefix {
    param(
        [string[]]$domains
    )

    $domains = $domains | ForEach-Object {
        if ($_ -notmatch "^@") {
            "*@" + $_
        }
        else {
            $_
        }
    }

    return $domains
}

function addSafeSenders {
    param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$domains
    )

    # Validate domain format (before adding @ prefix)
    foreach ($domain in $domains) {
        if ($domain -notmatch '^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$') {
            throw "Invalid domain format: $domain"
        }
    }

    $domains = $domains + (Add-AtPrefix -domains $domains)

    try {
        $mailboxes = Get-Mailbox -ErrorAction Stop
        foreach ($mailbox in $mailboxes) {
            try {
                Set-MailboxJunkEmailConfiguration -Identity $mailbox.Identity -TrustedSendersAndDomains @{Add = $domains } -ErrorAction Stop
                Write-Host "The following domains have been added to the safe senders list for $($mailbox.Identity): $($domains -join ', ') \n" -ForegroundColor green
            }
            catch {
                Write-Host "Failed to update safe senders for $($mailbox.Identity): $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
    catch {
        throw "Failed to retrieve mailboxes: $($_.Exception.Message)"
    }
}

function checkSafeSenders {
    Write-Host "Type an email address to check if it has the correct safe senders configuration."
    $email = Read-Host "Email address (or press enter to use a random one from your account)"

    # If the user didn't provide an email address, use a random one from the account that is a real mailbox
    if ($email -eq "") {
        $email = Get-Mailbox -ResultSize 1 | Select-Object -ExpandProperty PrimarySmtpAddress
        Write-Host "Using email address: $email"   
    }

    # Check if the email address is valid
    if ($email -notmatch "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$") {
        throw "Invalid email address: $email"
    }

    Write-Host "The safe sender configuration for $email is:"
    (Get-MailboxJunkEmailConfiguration -Identity $email).TrustedSendersAndDomains
    Write-Host "The safe sender configuration for $email."
}

function removeSafeSenders {
    param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$domains
    )

    # Validate domain format (before adding @ prefix)
    foreach ($domain in $domains) {
        if ($domain -notmatch '^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$') {
            throw "Invalid domain format: $domain"
        }
    }

    $domains = $domains + (Add-AtPrefix -domains $domains)

    try {
        $mailboxes = Get-Mailbox -ErrorAction Stop
        foreach ($mailbox in $mailboxes) {
            try {
                Set-MailboxJunkEmailConfiguration -Identity $mailbox.Identity -TrustedSendersAndDomains @{Remove = $domains } -ErrorAction Stop
                Write-Host "The following domains have been removed from the safe senders list for $($mailbox.Identity): $($domains -join ', ') \n" -ForegroundColor green
            }
            catch {
                Write-Host "Failed to update safe senders for $($mailbox.Identity): $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
    catch {
        throw "Failed to retrieve mailboxes: $($_.Exception.Message)"
    }
}
