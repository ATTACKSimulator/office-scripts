https://github.com/user-attachments/assets/62bb1e3e-7ac9-4ce4-82fa-f320b6b80574

# ATTACK Simulator Office Scripts

PowerShell scripts for configuring Microsoft 365 to recognize ATTACK Simulator as an authorized third-party phishing simulation platform.

The scripts download the current ATTACK Simulator sending IPs, email domains, and landing page domains, show the planned changes, and configure the selected Microsoft 365 controls through Exchange Online PowerShell.

## Contents

- [Requirements](#requirements)
- [What the scripts configure](#what-the-scripts-configure)
- [Safe URLs and Safe Links](#safe-urls-and-safe-links)
- [URL patterns](#url-patterns)
- [Available commands](#available-commands)
- [Usage](#usage)
- [Custom domains](#custom-domains)
- [Removing the configuration](#removing-the-configuration)
- [Limitations and troubleshooting](#limitations-and-troubleshooting)
- [Development](#development)

## Requirements

- PowerShell on Windows or macOS.
- A Microsoft 365 administrator account with permission to manage Exchange Online mail flow, anti-spam, Advanced Delivery, and mailbox safe-sender settings.
- The `ExchangeOnlineManagement` PowerShell module. The scripts offer to install it for the current user when it is missing.
- Network access to Microsoft 365 and `app.attacksimulator.com`.

The main workflow requires one Exchange Online sign-in. It does not use Microsoft Graph, Defender for Endpoint, or the deprecated `New-MgSecurityTiIndicator` cmdlet.

### Windows script execution

If Windows blocks local PowerShell scripts, enable them only for the current PowerShell process:

```powershell
Set-ExecutionPolicy Bypass -Scope Process
```

Closing that PowerShell window restores the previous execution-policy behavior.

## What the scripts configure

The full `whitelist.ps1` workflow configures:

1. **Allowed senders** — adds ATTACK Simulator domains to the default inbound anti-spam policy.
2. **Transport rule** — creates the ATTACK Simulator mail-flow rule.
3. **Mailbox safe senders** — adds the domains to mailbox safe-sender lists.
4. **Safe URLs** — allows simulation URLs in the Tenant Allow/Block List using the `AdvancedDelivery` subtype.
5. **Connection Filter** — adds the current ATTACK Simulator sending IPs to the default IP allow list.
6. **Advanced Delivery** — creates or updates the third-party phishing simulation rule with the current sending IPs and the real Mailman DKIM domains.

Before applying changes, the script displays the IPs, domains, URLs, and policies it plans to update.

## Safe URLs and Safe Links

The names are similar, but they are separate Microsoft 365 mechanisms. These scripts configure Safe URLs for Advanced Delivery and deliberately do not modify Safe Links policies.

| Mechanism | Microsoft 365 location | Purpose |
| --- | --- | --- |
| **Safe URLs** | Tenant Allow/Block List, URL allow entries with subtype `AdvancedDelivery` | Tells Microsoft Defender that the URLs belong to an authorized non-Microsoft phishing simulation. |
| **Safe Links** | Safe Links policies and their `DoNotRewriteUrls` lists | Microsoft time-of-click protection. Supported Outlook clients can call Safe Links through an API even when the visible URL is not wrapped. |

For email phishing simulations, Advanced Delivery is the authoritative configuration:

- Microsoft matches the actual source IP together with either the `5321.MailFrom` domain or the DKIM signing domain.
- Mailman signs using the sender domain itself. The legacy SendGrid convention `ats.<domain>` must not be used.
- Advanced Delivery prevents Safe Links from blocking or detonating URLs in recognized simulation messages, although URLs can remain wrapped.
- Microsoft warns that adding email phishing simulation URLs to `DoNotRewriteUrls` can produce unwanted URL-click alerts. The scripts therefore leave all Safe Links policies unchanged.
- Outlook for Mac 16.74 or later and Outlook for Windows 16.0.15317.10000 or later can still show **Verifying link** while performing an API-only Safe Links check. This does not by itself mean Advanced Delivery failed.

The `_safe-urls-add.ps1`, `_safe-urls-check.ps1`, and `_safe-urls-remove.ps1` commands manage only Tenant Allow/Block List entries with subtype `AdvancedDelivery`. They never call `Set-SafeLinksPolicy`.

Microsoft references:

- [Safe Links overview](https://learn.microsoft.com/en-us/microsoft-365/security/office-365-security/safe-links-about?view=o365-worldwide)
- [Advanced Delivery for non-Microsoft phishing simulations](https://learn.microsoft.com/en-us/defender-office-365/advanced-delivery-policy-configure)

## URL patterns

The scripts intentionally distinguish landing page domains from branded tracking hosts.

For a landing page domain such as `training.example`, the scripts manage:

```text
training.example/*
*.training.example/*
```

For a Mailman branded tracking host such as `links.sender.example`, the scripts manage only:

```text
links.sender.example/*
```

`*.links.sender.example/*` is not used and is never created by the current scripts. Older versions created that wildcard accidentally. Running the updated add or remove command cleans up those known legacy wildcard entries while preserving valid landing page wildcards.

## Available commands

Every component has matching add, check, and remove commands.

| Component | Add | Check | Remove |
| --- | --- | --- | --- |
| Allowed senders | `_allowed-senders-add.ps1` | `_allowed-senders-check.ps1` | `_allowed-senders-remove.ps1` |
| Mailbox safe senders | `_safe-senders-add.ps1` | `_safe-senders-check.ps1` | `_safe-senders-remove.ps1` |
| Advanced Delivery URLs | `_safe-urls-add.ps1` | `_safe-urls-check.ps1` | `_safe-urls-remove.ps1` |
| Transport rule | `_transport-rule-add.ps1` | `_transport-rule-check.ps1` | `_transport-rule-remove.ps1` |
| Microsoft 365 Defender | `_defender-add.ps1` | `_defender-check.ps1` | `_defender-remove.ps1` |

`whitelist.ps1` applies all add operations in one guided workflow.

## Usage

Clone the repository and enter its directory:

```bash
git clone https://github.com/ATTACKSimulator/office-scripts.git
cd office-scripts
```

Run the complete configuration:

```powershell
./whitelist.ps1
```

Or run one component independently, for example:

```powershell
./_safe-urls-add.ps1
./_safe-urls-check.ps1
```

The check commands are read-only. Add and remove commands show a confirmation prompt before connecting to Exchange Online.

## Custom domains

The scripts automatically download the current ATTACK Simulator defaults. They then ask whether you want to supply custom email or landing page domains:

```text
[?] Would you like to add custom email domains? (y/N)
[?] Would you like to add custom landing page domains? (y/N)
```

Pressing Enter selects **No** and uses the downloaded defaults. Only an explicit `y` or `Y` starts custom-domain input.

The prompts and related terminology are available in English, Spanish, Romanian, Greek, French, and German.

## Removing the configuration

To remove the ATTACK Simulator configuration, run:

```powershell
./_allowed-senders-remove.ps1
./_safe-senders-remove.ps1
./_safe-urls-remove.ps1
./_transport-rule-remove.ps1
./_defender-remove.ps1
```

The Safe URLs command removes current ATTACK Simulator-owned Advanced Delivery URL patterns and legacy `*.links.<domain>/*` entries. It never changes customer Safe Links policies or exclusions.

The Defender remove command removes the configured ATTACK Simulator IPs from the default Connection Filter policy and removes the existing third-party phishing simulation Advanced Delivery rule. Review the displayed plan before confirming removal.

## Limitations and troubleshooting

### Outlook displays Verifying link

Supported Outlook clients can perform a Safe Links API call at time of click without rewriting the visible URL. Confirm that the message matches Advanced Delivery by comparing the source IP and the `smtp.mailfrom` or DKIM `header.d` value from the received message with the tenant's Advanced Delivery configuration.

Do not add the simulation URL to `DoNotRewriteUrls` as a workaround. Microsoft documents that doing so can produce unwanted URL-click alerts for phishing simulations.

### Exchange Online cmdlets are missing

Update the Exchange Online module and reconnect:

```powershell
Update-Module ExchangeOnlineManagement
Import-Module ExchangeOnlineManagement
Connect-ExchangeOnline
```

The supported workflow does not require `Microsoft.Graph.Security` or any `*-MgSecurityTiIndicator` command.

### Changes are not immediately visible

Microsoft 365 configuration changes can take several minutes to propagate. Use the matching check command after propagation instead of repeatedly applying the add command.

## Development

The repository includes local tests that mock Microsoft 365 cmdlets and do not connect to a tenant:

```powershell
pwsh -NoProfile -File tests/data.tests.ps1
pwsh -NoProfile -File tests/defender.tests.ps1
pwsh -NoProfile -File tests/safe-urls.tests.ps1
```

Contributions should preserve existing customer configuration, avoid broad policy replacement, and include regression coverage for every changed operation.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## Contact

For support, open an issue in the [ATTACK Simulator office-scripts repository](https://github.com/ATTACKSimulator/office-scripts/issues) or email [support@attacksimulator.com](mailto:support@attacksimulator.com).
