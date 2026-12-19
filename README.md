https://github.com/user-attachments/assets/62bb1e3e-7ac9-4ce4-82fa-f320b6b80574

# ATTACK Simulator Office Scripts

PowerShell scripts for configuring Microsoft 365 to recognize ATTACK Simulator as an authorized third-party phishing simulation platform.

The scripts download the current ATTACK Simulator sending IPs, email domains, and landing page domains, show the planned changes, and configure the selected Microsoft 365 controls through Exchange Online PowerShell.

## Contents

- [Requirements](#requirements)
- [What the scripts configure](#what-the-scripts-configure)
- [Safe URLs and Safe Links](#safe-urls-and-safe-links)
- [Simulation URLs cleanup](#simulation-urls-cleanup)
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

1. **Allowed senders** — adds the ATTACK Simulator sender domains to the default inbound anti-spam policy, and removes the landing page domains earlier versions added there.
2. **Transport rule** — creates the ATTACK Simulator mail-flow rule for the current sending IPs (SCL -1), or updates an existing rule whose IPs are out of date. It matches sending IPs only, never a message header.
3. **Mailbox safe senders** — adds the sender domains to the safe-sender list of every mailbox, and removes the landing page domains earlier versions added there.
4. **Simulation URLs cleanup** — removes the ATTACK Simulator entries that earlier versions added to the Tenant Allow/Block List (`AdvancedDelivery` URLs). Nothing is added there any more.
5. **Connection Filter** — adds the current ATTACK Simulator sending IPs to the default IP allow list.
6. **Advanced Delivery** — creates or updates the third-party phishing simulation rule with the current sending IPs and, as domains, each sender domain and `ats.<sender domain>`. On a tenant where Advanced Delivery was never set up, it first creates the policy the rule belongs to (`PhishSimOverridePolicy`).

Before applying changes, the script displays the IPs, domains, URLs, and policies it plans to update.

## Safe URLs and Safe Links

The names are similar, but they are separate Microsoft 365 mechanisms. These scripts configure Safe URLs for Advanced Delivery and deliberately do not modify Safe Links policies.

| Mechanism | Microsoft 365 location | Purpose |
| --- | --- | --- |
| **Safe URLs** | Tenant Allow/Block List, URL allow entries with subtype `AdvancedDelivery` | Tells Microsoft Defender that the URLs belong to an authorized non-Microsoft phishing simulation. |
| **Safe Links** | Safe Links policies and their `DoNotRewriteUrls` lists | Microsoft time-of-click protection. Supported Outlook clients can call Safe Links through an API even when the visible URL is not wrapped. |

How the scripts use them:

- **Simulation URLs to allow** (Tenant Allow/Block List, subtype `AdvancedDelivery`) stay empty. Microsoft allows the links of an email simulation that Advanced Delivery recognises, at delivery and at click time; the field is for simulations in Teams or Office documents.
- **Advanced Delivery domains.** Microsoft matches a rule's domain against the message's MAIL FROM domain or a DKIM `d=` domain, and needs one domain and one IP to match. ATTACK Simulator's mail is signed first with `d=<sender domain>`, so the sender domain always matches. `ats.<sender domain>` matches the extra signature of the mail service's optional ATS compatibility mode, and is kept beside it.
- Safe Links policies are not modified.
- Microsoft warns that adding email phishing simulation URLs to `DoNotRewriteUrls` can produce unwanted URL-click alerts. The scripts therefore leave all Safe Links policies unchanged.
- Outlook for Mac 16.74 or later and Outlook for Windows 16.0.15317.10000 or later can still show **Verifying link** while performing an API-only Safe Links check. This does not by itself mean Advanced Delivery failed.

The `_safe-urls-*` commands touch only Tenant Allow/Block List entries with subtype `AdvancedDelivery`, and only the ones ATTACK Simulator added. They never call `Set-SafeLinksPolicy`.

Microsoft references:

- [Safe Links overview](https://learn.microsoft.com/en-us/microsoft-365/security/office-365-security/safe-links-about?view=o365-worldwide)
- [Advanced Delivery for non-Microsoft phishing simulations](https://learn.microsoft.com/en-us/defender-office-365/advanced-delivery-policy-configure)

## Simulation URLs cleanup

Earlier versions added every landing page domain to Simulation URLs, `s3-eu-west-1.amazonaws.com` included. That last entry exempted every page hosted on Amazon S3 in Ireland, real phishing included. Since 2026-11-27:

- `_safe-urls-add.ps1` adds nothing; it lists what an earlier version left behind.
- `_safe-urls-check.ps1` lists the same entries (read-only).
- `_safe-urls-remove.ps1` and `whitelist.ps1` remove them.

For a landing page domain such as `training.example` the entries are `training.example/*` and `*.training.example/*`; the retired hosts `s3-eu-west-1.amazonaws.com` and `guardme.site` are always included. Entries you added yourself are never touched.

## Available commands

Every component has matching add, check, and remove commands.

| Component | Add | Check | Remove |
| --- | --- | --- | --- |
| Allowed senders | `_allowed-senders-add.ps1` | `_allowed-senders-check.ps1` | `_allowed-senders-remove.ps1` |
| Mailbox safe senders | `_safe-senders-add.ps1` | `_safe-senders-check.ps1` | `_safe-senders-remove.ps1` |
| Simulation URLs (cleanup only) | `_safe-urls-add.ps1` (lists, adds nothing) | `_safe-urls-check.ps1` | `_safe-urls-remove.ps1` |
| Transport rule | `_transport-rule-add.ps1` | `_transport-rule-check.ps1` | `_transport-rule-remove.ps1` |
| Microsoft Defender for Office 365 | `_defender-add.ps1` | `_defender-check.ps1` | `_defender-remove.ps1` |

`whitelist.ps1` applies all add operations in one guided workflow.

## Usage

Download the latest release and enter its folder:

```powershell
Invoke-WebRequest https://github.com/ATTACKSimulator/office-scripts/releases/latest/download/office-scripts.zip -OutFile office-scripts.zip
Expand-Archive office-scripts.zip -DestinationPath .
cd office-scripts
```

Every release, with what it changed, is listed on the [releases page](https://github.com/ATTACKSimulator/office-scripts/releases). The `main` branch can be ahead of the latest release: run a release unless ATTACK Simulator support asks otherwise.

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

The scripts automatically download the current ATTACK Simulator defaults. They then ask whether you want to supply custom email domains, and the commands that use landing page domains (`_allowed-senders-remove.ps1`, `_safe-senders-remove.ps1` and the `_safe-urls-*.ps1` commands) also ask for custom landing page domains:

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

The Simulation URLs command removes the ATTACK Simulator entries an earlier version added (current landing page domains and the retired hosts). It never changes entries you added, customer Safe Links policies or exclusions.

The Defender remove command takes ATTACK Simulator's IPs, current and retired, out of the default Connection Filter policy, and ATTACK Simulator's IPs and domains out of the third-party phishing simulation Advanced Delivery rule. Every other entry stays, other vendors' and your own; the Advanced Delivery rule itself is removed only when nothing else is left in it.

## Limitations and troubleshooting

### Outlook displays Verifying link

Supported Outlook clients can perform a Safe Links API call at time of click without rewriting the visible URL. The scripts deliberately leave Safe Links policies unchanged.

Do not add the simulation URL to `DoNotRewriteUrls` as a workaround. Microsoft documents that doing so can produce unwanted URL-click alerts for phishing simulations.

### Exchange Online cmdlets are missing

Update the Exchange Online module and reconnect:

```powershell
Update-Module ExchangeOnlineManagement
Import-Module ExchangeOnlineManagement
Connect-ExchangeOnline
```

The supported workflow does not require `Microsoft.Graph.Security` or any `*-MgSecurityTiIndicator` command.

### The browser warns about a non-secure form after you sign in

When the sign-in opens in a browser, as it does on macOS, the browser can warn that the form will be sent in a way that is not secure, right after you sign in. This comes from Microsoft's sign-in library, not from these scripts: since MSAL.NET 4.82.0 (ExchangeOnlineManagement 3.11.1 includes 4.90.0), the sign-in answer is posted as a form to `http://localhost:<port>`, where the PowerShell session on your own computer is waiting for it. Browsers warn about any form sent from an `https` page to an `http` address. The answer does not leave your computer, so you can send the form. If the browser shows the address and it is not `localhost` or `127.0.0.1`, cancel.

### Changes are not immediately visible

Microsoft 365 configuration changes can take several minutes to propagate. Use the matching check command after propagation instead of repeatedly applying the add command.

## Development

The repository includes local tests that mock Microsoft 365 cmdlets and do not connect to a tenant:

```powershell
pwsh -NoProfile -File tests/allowed-senders.tests.ps1
pwsh -NoProfile -File tests/custom.tests.ps1
pwsh -NoProfile -File tests/data.tests.ps1
pwsh -NoProfile -File tests/defender.tests.ps1
pwsh -NoProfile -File tests/download.tests.ps1
pwsh -NoProfile -File tests/i18n.tests.ps1
pwsh -NoProfile -File tests/license.tests.ps1
pwsh -NoProfile -File tests/review.tests.ps1
pwsh -NoProfile -File tests/safe-senders.tests.ps1
pwsh -NoProfile -File tests/safe-urls.tests.ps1
pwsh -NoProfile -File tests/steps.tests.ps1
pwsh -NoProfile -File tests/transport-rule.tests.ps1
```

Contributions should preserve existing customer configuration, avoid broad policy replacement, and include regression coverage for every changed operation.

## Changes

### 2026-12-19 (v1.2.0)

- **Advanced Delivery limits are checked first.** The rule holds at most 10 sending IPs and 50 domains, every vendor's together. When ATTACK Simulator's entries do not fit, the rule is left as it is and the step says how full the rule is and how much of it belongs to others, instead of Microsoft 365's bare "out of range".
- **A rule that cannot stay is left alone.** Microsoft 365 refuses an Advanced Delivery rule with no IP or no domain. When removing ATTACK Simulator's entries would leave one, `_defender-remove.ps1` leaves the rule as it is, ATTACK Simulator's entries included, and lists the other entries, which do nothing on their own. If they are no longer used, remove them in the Microsoft Defender portal and run the command again.
- **Failed reads stop the step.** A passing network error while reading the Advanced Delivery rule, the connection filter policy or the Simulation URLs no longer looks like "nothing there".
- **Fewer questions.** `whitelist.ps1` and the Defender commands no longer ask for custom landing page domains, which they never used.
- **Simulation URLs are removed ten at a time** instead of one call per entry.
- **Product name.** The texts say Microsoft Defender for Office 365, the current name of the product these settings belong to.

### 2026-12-19 (v1.1.0)

- **Other vendors' entries are kept.** Microsoft 365 has one Advanced Delivery rule per tenant, shared by every phishing simulation vendor. Earlier versions removed from it every IP and domain that was not ATTACK Simulator's, and `_defender-remove.ps1` deleted the whole rule. Now only ATTACK Simulator's entries are added or removed; the rule is deleted only when nothing else is left in it. The connection filter IP allow list is treated the same way.
- **Retired IPs are removed.** `168.245.96.234` and `159.183.233.198`, shared SendGrid addresses ATTACK Simulator no longer sends from, are taken out of the connection filter IP allow list and of Advanced Delivery. Earlier versions added them and never took them out. `_defender-check.ps1` lists any that are still there.
- **A failed step no longer stops the others.** Each step of `whitelist.ps1` runs even if one before it fails, for example on a passing Microsoft 365 network error. The end lists the steps that did not finish; running the script again finishes them.
- **Sign-in warning explained.** On macOS the browser can warn about a non-secure form after you sign in; see [Limitations and troubleshooting](#limitations-and-troubleshooting).
- **Quieter clean-up.** Removing old Simulation URLs no longer prints the objects Microsoft 365 returns for each entry.

### 2026-12-17

- **License**: the scripts are proprietary software of ATTACK Simulator S.R.L., licensed only for use with ATTACK Simulator (see [LICENSE](LICENSE)). Earlier versions were described as MIT licensed.
- **Custom domains** are accepted again in `whitelist.ps1` and the allowed senders commands. A validator with the same name, PowerShell names being case-insensitive, made every custom domain be asked for again.
- **Advanced Delivery** creates the `PhishSimOverridePolicy` policy when the tenant has none. On a new tenant the rule could not be created without it.
- **Mailbox safe senders** are sent to every mailbox. Exchange Online returns 1000 mailboxes unless asked for all, so in larger tenants the mailboxes after the first 1000 were skipped.
- **Allowed senders and safe senders** list only the sender domains. Landing page domains send no mail: listed there, they let any message that claimed to come from one skip the tenant's spam filter. The scripts remove the ones earlier versions added: the current ATTACK Simulator landing page domains and the retired hosts `s3-eu-west-1.amazonaws.com` and `guardme.site`. A sender domain is never removed: neither one being added nor an ATTACK Simulator sender domain (`securityawareness.pro` is both), even when custom sender domains are added. Custom domains you type are never removed. `_allowed-senders-add.ps1` and `_safe-senders-add.ps1` no longer ask for landing page domains.

### 2026-11-27

- **Advanced Delivery** lists each sender domain and `ats.<sender domain>`. The sender domain is the `d=` of the first DKIM signature on every ATTACK Simulator message; `ats.<domain>` alone matched only while the mail service's optional ATS signature was on.
- **Simulation URLs** are no longer added; the scripts remove the entries earlier versions added, the whole-S3 wildcard included.
- **Transport rule** uses the downloaded sending IPs. It used to default to `168.245.96.234`, a retired, shared SendGrid address, and an existing rule was never updated.

## License

These scripts are proprietary software of ATTACK Simulator S.R.L. Customers and partners of ATTACK Simulator may run them, unmodified, to configure a Microsoft 365 tenant for ATTACK Simulator. Copying, modifying, redistributing or using them with any other product is not permitted. See [LICENSE](LICENSE).

## Contact

For support, open an issue in the [ATTACK Simulator office-scripts repository](https://github.com/ATTACKSimulator/office-scripts/issues) or email [support@attacksimulator.com](mailto:support@attacksimulator.com).
