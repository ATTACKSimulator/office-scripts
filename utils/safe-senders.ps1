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
        [string[]]$domains,
        # domains an earlier version made safe senders that must not stay (retiredSenderDomains)
        [string[]]$retire = @()
    )

    # a function that found nothing to retire hands over $null, not @()
    $retire = @($retire | Where-Object { $_ })

    # Validate domain format (before adding @ prefix)
    foreach ($domain in $domains + $retire) {
        if ($domain -notmatch '^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$') {
            throw (t "invalid_domain" $domain)
        }
    }

    $domains = $domains + (Add-AtPrefix -domains $domains)
    $change = @{ Add = $domains }
    if ($retire.Count -gt 0) {
        $change.Remove = $retire + (Add-AtPrefix -domains $retire)
    }

    try {
        # Exchange Online returns the first 1000 mailboxes unless told otherwise
        $mailboxes = Get-Mailbox -ResultSize Unlimited -ErrorAction Stop
        foreach ($mailbox in $mailboxes) {
            try {
                Set-MailboxJunkEmailConfiguration -Identity $mailbox.Identity -TrustedSendersAndDomains $change -ErrorAction Stop
                Write-Host (t "domains_added_safe_senders" @($mailbox.Identity, ($domains -join ', '))) -ForegroundColor green
            }
            catch {
                Write-Host (t "failed_update_safe_senders" @($mailbox.Identity, $_.Exception.Message)) -ForegroundColor Red
            }
        }
    }
    catch {
        throw (t "failed_retrieve_mailboxes" $_.Exception.Message)
    }
}

function checkSafeSenders {
    Write-Host (t "enter_email_check")
    $email = Read-Host (t "email_prompt")

    # If the user didn't provide an email address, use a random one from the account that is a real mailbox
    if ($email -eq "") {
        $email = Get-Mailbox -ResultSize 1 | Select-Object -ExpandProperty PrimarySmtpAddress
        Write-Host (t "using_email" $email)
    }

    # Check if the email address is valid
    if ($email -notmatch "^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$") {
        throw (t "invalid_email" $email)
    }

    Write-Host (t "safe_sender_config_for" $email)
    (Get-MailboxJunkEmailConfiguration -Identity $email).TrustedSendersAndDomains
    Write-Host (t "safe_sender_config_complete" $email)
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
            throw (t "invalid_domain" $domain)
        }
    }

    $domains = $domains + (Add-AtPrefix -domains $domains)

    try {
        $mailboxes = Get-Mailbox -ResultSize Unlimited -ErrorAction Stop
        foreach ($mailbox in $mailboxes) {
            try {
                Set-MailboxJunkEmailConfiguration -Identity $mailbox.Identity -TrustedSendersAndDomains @{Remove = $domains } -ErrorAction Stop
                Write-Host (t "domains_removed_safe_senders" @($mailbox.Identity, ($domains -join ', '))) -ForegroundColor green
            }
            catch {
                Write-Host (t "failed_update_safe_senders" @($mailbox.Identity, $_.Exception.Message)) -ForegroundColor Red
            }
        }
    }
    catch {
        throw (t "failed_retrieve_mailboxes" $_.Exception.Message)
    }
}
