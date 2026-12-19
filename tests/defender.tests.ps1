# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

$ErrorActionPreference = "Stop"
# an administrator's profile may turn strict mode on: the scripts must run under it
Set-StrictMode -Version Latest

function assertTrue {
    param([bool]$condition, [string]$message)
    if (-not $condition) {
        throw $message
    }
}

# t returns the key and the values a message shows, so a check's report can be
# read for every entry it names
function t {
    param([string]$key, $params)
    $values = @($params) -join " | "
    if (-not $values) {
        return $key
    }
    return "$key $values"
}

# a list as one text in a fixed order: Exchange takes a list in any order
function sortedText {
    param($values)
    return (@($values | Where-Object { $_ }) | Sort-Object) -join ","
}

# the number of values in a list a mock recorded ($null when not passed)
function valueCount {
    param($values)
    return @($values | Where-Object { $_ }).Count
}

# the most domains one recorded call gave Exchange
function largestDomainBatch {
    $counts = @($script:SimulationNewCalls | ForEach-Object { valueCount $_.Domains }) +
        @($script:SimulationSetCalls | ForEach-Object { valueCount $_.AddDomains })
    return ($counts | Measure-Object -Maximum).Maximum
}

# a function that returns no IP hands over $null, not an empty array
function nothingToRetire { return @() }

# test addresses from one range, "192.0.2.1" to "192.0.2.6" for 1..6
function testIps {
    param([string]$prefix, [int]$from, [int]$to)
    return @($from..$to | ForEach-Object { "$prefix.$_" })
}

# Runs a command and keeps what it showed with Write-Host and the message it
# failed with ($null when it did not fail). Write-Host writes to the
# information stream: a value the command returns is not taken for a line
# on the screen.
function outcomeOf {
    param([scriptblock]$command)
    $shown = [System.Collections.Generic.List[string]]::new()
    $failure = $null
    try {
        & $command 6>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.InformationRecord]) {
                $shown.Add("$_")
            }
        }
    } catch {
        $failure = $_.Exception.Message
    }
    return [pscustomobject]@{ Shown = @($shown); Failure = $failure }
}

# the entries a message names after its key, "key a, b" giving a and b
function namedIn {
    param([string[]]$lines, [string]$key)
    return @($lines | Where-Object { $_ -like "$key *" } | ForEach-Object { $_.Substring($key.Length + 1) -split ", " })
}

$script:ConnectionPolicy = $null
$script:Simulation = $null
$script:Policy = $null
$script:Reads = @()

# Exchange hands its lists back as its own value types (IP ranges, domain
# names), which print as the address but are not equal to it as text:
# "192.0.2.1" -in @(<such values>) is false
class ExchangeValue {
    hidden [string]$Text
    ExchangeValue([string]$text) { $this.Text = $text }
    [string] ToString() { return $this.Text }
}

function exchangeValues {
    param([string[]]$values)
    return @($values | ForEach-Object { [ExchangeValue]::new($_) })
}

function useAllowList {
    param([string[]]$entries)
    $script:ConnectionPolicy = [pscustomobject]@{
        Identity = "Default"
        IPAllowList = @(exchangeValues $entries)
    }
}

# Advanced Delivery has one rule per tenant, shared by every simulation vendor
function useRule {
    param([string[]]$ips, [string[]]$domains)
    $script:Simulation = [pscustomobject]@{
        Identity = "simulation-1"
        SenderIpRanges = @(exchangeValues $ips)
        Domains = @(exchangeValues $domains)
    }
}

# every scenario starts from no recorded call
function resetCalls {
    $script:ConnectionSetCalls = @()
    $script:SimulationNewCalls = @()
    $script:SimulationSetCalls = @()
    $script:SimulationRemoveCalls = @()
    $script:PolicyNewCalls = @()
    $script:Calls = @()
    $script:Reads = @()
}

# A read Exchange cannot finish (a passing network error, an expired session)
# may only report an error and return nothing, and the code would take the
# tenant for one without the policy or the rule. Each read is recorded with
# the ErrorAction it was given.
function recordRead {
    param([string]$command, $errorAction)
    $script:Reads += [pscustomobject]@{ Command = $command; ErrorAction = $errorAction }
}

function Get-HostedConnectionFilterPolicy {
    param($Identity, $ErrorAction)
    recordRead "Get-HostedConnectionFilterPolicy" $ErrorAction
    return $script:ConnectionPolicy
}

# The allow list is changed with Exchange's @{ Add = ...; Remove = ... } form,
# never rewritten whole, so no entry of someone else's is ever in the change
function Set-HostedConnectionFilterPolicy {
    param($Identity, $IPAllowList, $ErrorAction)
    $script:ConnectionSetCalls += [pscustomobject]@{
        Identity = $Identity
        Change = $IPAllowList
        ErrorAction = $ErrorAction
    }
}

# A tenant without the rule gets nothing back, and no error
function Get-ExoPhishSimOverrideRule {
    param($ErrorAction)
    recordRead "Get-ExoPhishSimOverrideRule" $ErrorAction
    return $script:Simulation
}

# A tenant where nobody configured Advanced Delivery has no policy either
function Get-PhishSimOverridePolicy {
    param($ErrorAction)
    return $script:Policy
}

function New-PhishSimOverridePolicy {
    param($Name, $ErrorAction)
    $script:Calls += "New-PhishSimOverridePolicy"
    $script:PolicyNewCalls += [pscustomobject]@{ Name = $Name; ErrorAction = $ErrorAction }
    $script:Policy = [pscustomobject]@{ Identity = $Name }
}

# Exchange names the rule it creates: the domains past the first 20 go to it
# by that name, read back once it exists
function New-ExoPhishSimOverrideRule {
    param($Policy, $SenderIpRanges, $Domains, $ErrorAction)
    $script:Calls += "New-ExoPhishSimOverrideRule"
    $script:SimulationNewCalls += [pscustomobject]@{
        Policy = $Policy
        SenderIpRanges = @($SenderIpRanges)
        Domains = @($Domains)
    }
    $script:Simulation = [pscustomobject]@{
        Identity = "new-rule"
        SenderIpRanges = @(exchangeValues $SenderIpRanges)
        Domains = @(exchangeValues $Domains)
    }
}

function Set-ExoPhishSimOverrideRule {
    param(
        $Identity,
        $AddSenderIpRanges,
        $RemoveSenderIpRanges,
        $AddDomains,
        $RemoveDomains,
        $ErrorAction
    )
    $script:SimulationSetCalls += [pscustomobject]@{
        Identity = $Identity
        AddSenderIpRanges = @($AddSenderIpRanges)
        RemoveSenderIpRanges = @($RemoveSenderIpRanges)
        AddDomains = @($AddDomains)
        RemoveDomains = @($RemoveDomains)
        ErrorAction = $ErrorAction
        BoundParameters = @($PSBoundParameters.Keys)
    }
}

function Remove-ExoPhishSimOverrideRule {
    param($Identity, [switch]$Confirm, $ErrorAction)
    $script:SimulationRemoveCalls += [pscustomobject]@{
        Identity = $Identity
        ConfirmGiven = $PSBoundParameters.ContainsKey("Confirm")
        Confirm = $Confirm.IsPresent
        ErrorAction = $ErrorAction
    }
}

. "$PSScriptRoot/../utils/defender.ps1"

# A new tenant: no rule and no policy
useAllowList @("192.0.2.1")
resetCalls
addDefender `
    -ips @("192.0.2.1", "192.0.2.2") `
    -emailDomains @("example.com")

assertTrue ($script:ConnectionSetCalls.Count -eq 1) "add must update the default connection policy"
$change = $script:ConnectionSetCalls[0].Change
assertTrue ($change -is [System.Collections.IDictionary]) "add must change the allow list with Exchange's Add and Remove, never rewrite it whole"
assertTrue ((sortedText $change["Add"]) -eq "192.0.2.2") "add must add only our IP the allow list lacks"
assertTrue (-not $change.Contains("Remove")) "add without IPs to retire must remove nothing"
assertTrue ($script:ConnectionSetCalls[0].ErrorAction -eq "Stop") "an allow list that cannot be changed must stop the step, not report success"
assertTrue ($script:SimulationNewCalls.Count -eq 1) "add must create Advanced Delivery when missing"
assertTrue ($script:SimulationNewCalls[0].Policy -eq "PhishSimOverridePolicy") "add must use the phishing simulation policy"
assertTrue ($script:SimulationSetCalls.Count -eq 0) "a new rule with 20 domains or fewer must need no further call"
assertTrue ($script:PolicyNewCalls.Count -eq 1) "add must create the phishing simulation policy a new tenant lacks"
assertTrue ($script:PolicyNewCalls[0].Name -eq "PhishSimOverridePolicy") "the policy must have the name Microsoft gives it"
assertTrue ($script:PolicyNewCalls[0].ErrorAction -eq "Stop") "a policy that cannot be created must stop the step, not report success"
assertTrue (($script:Calls -join ",") -eq "New-PhishSimOverridePolicy,New-ExoPhishSimOverrideRule") "the policy must exist before its rule is created"

# a tenant that has the policy (set up in the portal, or by an earlier run) keeps it
$script:Simulation = $null
resetCalls
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1")
assertTrue ($script:PolicyNewCalls.Count -eq 0) "add must not create a second phishing simulation policy"
assertTrue ($script:SimulationNewCalls.Count -eq 1) "add must create the rule in the existing policy"
# Advanced Delivery matches the DKIM d= domain: Mailman signs with the sender
# domain itself, and with ats.<domain> only under its opt-in ATS compatibility
assertTrue ($script:SimulationNewCalls[0].Domains -contains "example.com") "add must list the sender domain, the d= of Mailman's DKIM signature"
assertTrue ($script:SimulationNewCalls[0].Domains -contains "ats.example.com") "add must keep ats.<domain> for Mailman's ATS signature"
assertTrue ($script:SimulationNewCalls[0].Domains.Count -eq 2) "add must list each domain once"
$mixed = getSimulationSenderDomains -emailDomains @(" Example.COM ", "example.com")
assertTrue (($mixed -join ",") -eq "example.com,ats.example.com") "simulation domains must be trimmed, lower case and unique"

# Exchange takes at most 20 domains in one call. Our 14 sender domains are 28
# simulation domains: a new rule gets 20, one more call adds the other 8.
$senderDomains = @(1..14 | ForEach-Object { "sender$_.example" })
$simulationDomains = getSimulationSenderDomains -emailDomains $senderDomains
$script:Simulation = $null
resetCalls
addAdvancedDeliverySettings -emailDomains $senderDomains -ips @("192.0.2.1")
assertTrue ($script:SimulationNewCalls.Count -eq 1) "add must create one rule for many domains"
assertTrue ($script:SimulationNewCalls[0].Domains.Count -eq 20) "a new rule must start with 20 domains, Exchange's limit for one call"
assertTrue ($script:SimulationSetCalls.Count -eq 1) "the 8 domains past the first 20 must go in one more call"
$batch = $script:SimulationSetCalls[0]
assertTrue ($batch.Identity -eq "new-rule") "the further domains must go to the rule just created"
assertTrue ((valueCount $batch.AddDomains) -eq 8) "the further call must add the 8 domains left"
assertTrue ((sortedText $batch.BoundParameters) -eq "AddDomains,ErrorAction,Identity") "a further call must only add domains"
assertTrue ($batch.ErrorAction -eq "Stop") "a further batch that fails must stop the step, not report success"
$sent = @($script:SimulationNewCalls[0].Domains) + @($batch.AddDomains)
assertTrue (((sortedText $sent) -eq (sortedText $simulationDomains)) -and ($sent.Count -eq 28)) "every simulation domain must reach the new rule, once"
assertTrue ((largestDomainBatch) -le 20) "no call creating a rule may carry more than 20 domains"

# an existing rule: the first call carries the IP changes and the first 20
# missing domains, each further call 20 more domains at most
useRule -ips @("198.51.100.9", "203.0.113.9") -domains @("vendor.example")
resetCalls
addAdvancedDeliverySettings -emailDomains $senderDomains -ips @("192.0.2.1") -retire @("203.0.113.9")
assertTrue ($script:SimulationSetCalls.Count -eq 2) "28 missing domains must take two calls"
$first = $script:SimulationSetCalls[0]
$second = $script:SimulationSetCalls[1]
assertTrue (((sortedText $first.AddSenderIpRanges) -eq "192.0.2.1") -and ((sortedText $first.RemoveSenderIpRanges) -eq "203.0.113.9")) "the first call must carry the IP changes"
assertTrue ((valueCount $first.AddDomains) -eq 20) "the first call must add the first 20 missing domains"
assertTrue (((sortedText $second.BoundParameters) -eq "AddDomains,ErrorAction,Identity") -and ($second.Identity -eq "simulation-1")) "a further call must only add domains to the same rule"
$sent = @($first.AddDomains) + @($second.AddDomains)
assertTrue (((sortedText $sent) -eq (sortedText $simulationDomains)) -and ($sent.Count -eq 28)) "every missing simulation domain must be added, once"
assertTrue ((largestDomainBatch) -le 20) "no call updating a rule may carry more than 20 domains"

# The connection filter allow list is shared with the customer and other
# vendors: only our current IPs are added, and only our retired ones taken out
useAllowList @("198.51.100.7", "203.0.113.9", "198.51.100.0/24", "192.0.2.1")
resetCalls
addIpsToConnectionFilterPolicy -ips @("192.0.2.1", "192.0.2.2", "192.0.2.2") -retire @("203.0.113.9", "203.0.113.10")
assertTrue ($script:ConnectionSetCalls.Count -eq 1) "add must update the allow list once"
$change = $script:ConnectionSetCalls[0].Change
assertTrue ($change -is [System.Collections.IDictionary]) "add must change the allow list with Exchange's Add and Remove, never rewrite it whole"
assertTrue ((sortedText $change["Add"]) -eq "192.0.2.2") "add must add each missing IP once"
assertTrue ((sortedText $change["Remove"]) -eq "203.0.113.9") "add must take out only our retired IP the allow list has"
assertTrue (-not (($change["Remove"] -contains "198.51.100.7") -or ($change["Remove"] -contains "198.51.100.0/24"))) "add must keep every entry that is not ours"
assertTrue ($script:ConnectionSetCalls[0].ErrorAction -eq "Stop") "an allow list that cannot be changed must stop the step, not report success"

useAllowList @("198.51.100.7", "192.0.2.1")
resetCalls
addIpsToConnectionFilterPolicy -ips @("192.0.2.1") -retire @("203.0.113.9")
assertTrue ($script:ConnectionSetCalls.Count -eq 0) "add must not touch an allow list that has our IPs and none of our retired ones"

# a tenant whose allow list is empty
useAllowList @()
resetCalls
addIpsToConnectionFilterPolicy -ips @("192.0.2.1") -retire (nothingToRetire)
assertTrue ((sortedText $script:ConnectionSetCalls[0].Change["Add"]) -eq "192.0.2.1") "add must fill an empty allow list and accept an empty list of IPs to retire"
assertTrue (-not $script:ConnectionSetCalls[0].Change.Contains("Remove")) "add must not pass an empty Remove"

# An update adds what is ours and missing, and takes out only our retired IPs:
# another vendor's IPs and every domain stay
useRule -ips @("192.0.2.1", "198.51.100.9", "203.0.113.9") -domains @("ats.old.example", "vendor.example")
resetCalls
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1", "192.0.2.2") -retire @("203.0.113.9", "203.0.113.10")

assertTrue ($script:SimulationSetCalls.Count -eq 1) "add must update existing Advanced Delivery settings"
$update = $script:SimulationSetCalls[0]
assertTrue ($update.Identity -eq "simulation-1") "update must target the existing rule"
assertTrue ((sortedText $update.AddSenderIpRanges) -eq "192.0.2.2") "update must add only our missing IP"
assertTrue ((sortedText $update.AddDomains) -eq "ats.example.com,example.com") "update must add the sender domain and ats.<domain>, the ones missing"
assertTrue ((sortedText $update.RemoveSenderIpRanges) -eq "203.0.113.9") "update must take out only our retired IP the rule still lists"
assertTrue (-not ($update.RemoveSenderIpRanges -contains "198.51.100.9")) "update must keep another vendor's IP"
assertTrue (-not ($update.BoundParameters -contains "RemoveDomains")) "update must keep every domain, a simulation domain that is not ours today included"
assertTrue ($update.ErrorAction -eq "Stop") "a rule that cannot be updated must stop the step, not report success"

# a list with nothing to change is left out, so Exchange is never handed an
# empty change
useRule -ips @("192.0.2.1", "198.51.100.9") -domains @("example.com", "ats.example.com", "vendor.example")
resetCalls
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1", "192.0.2.2")
assertTrue ($script:SimulationSetCalls.Count -eq 1) "add must add our missing IP to a shared rule"
$bound = $script:SimulationSetCalls[0].BoundParameters
assertTrue ($bound -contains "AddSenderIpRanges") "update must pass the IP it adds"
assertTrue (@("AddDomains", "RemoveSenderIpRanges", "RemoveDomains" | Where-Object { $bound -contains $_ }).Count -eq 0) "update must not pass a list with nothing in it, nor take out anything without IPs to retire"

useRule -ips @("192.0.2.1", "203.0.113.9") -domains @("example.com", "ats.example.com")
resetCalls
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1") -retire @("203.0.113.9")
assertTrue ($script:SimulationSetCalls.Count -eq 1) "add must take a retired IP out of an otherwise complete rule"
$bound = $script:SimulationSetCalls[0].BoundParameters
assertTrue ((sortedText $script:SimulationSetCalls[0].RemoveSenderIpRanges) -eq "203.0.113.9") "update must take out the retired IP"
assertTrue (@("AddSenderIpRanges", "AddDomains", "RemoveDomains" | Where-Object { $bound -contains $_ }).Count -eq 0) "update must pass only the list that changes"

useRule -ips @("192.0.2.1", "198.51.100.9") -domains @("example.com", "ats.example.com", "vendor.example")
resetCalls
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1") -retire @("203.0.113.9")
addAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1") -retire (nothingToRetire)
assertTrue ($script:SimulationSetCalls.Count -eq 0) "add must not touch a rule that has all of ours, whatever other vendors listed"

# Microsoft refuses an 11th IP in the rule (measured on a test tenant,
# 2026-12-19) and documents 50 domains at most. The rule is shared, so what it
# would hold after our change counts, other vendors' entries included.
# Exchange would refuse the change, or refuse a later batch of domains after
# the first went in: nothing is written, and the step fails with the counts
# an administrator needs to make room.
assertTrue ((Test-Path variable:script:PhishSimMaxIps) -and $script:PhishSimMaxIps -eq 10) "the rule must be held to 10 IPs, Microsoft's limit"
assertTrue ((Test-Path variable:script:PhishSimMaxDomains) -and $script:PhishSimMaxDomains -eq 50) "the rule must be held to 50 domains, Microsoft's limit"

# 5 IPs of another vendor's, one of ours and our retired one. Our 6 IPs leave
# 11: the retired IP comes out, a retired IP the rule does not list changes
# nothing, and our IP already there counts once.
$ourIps = testIps "192.0.2" 1 6
useRule -ips (@(testIps "198.51.100" 1 5) + @("192.0.2.1", "203.0.113.9")) -domains @("send.example", "ats.send.example", "vendor.example")
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains @("send.example") -ips $ourIps -retire @("203.0.113.9", "203.0.113.10") }
assertTrue (($script:SimulationSetCalls.Count + $script:SimulationNewCalls.Count) -eq 0) "add must not change a rule it would leave with 11 IPs"
assertTrue ("$($outcome.Failure)".StartsWith("advanced_delivery_full")) "add must fail the step with advanced_delivery_full when the rule would hold more than 10 IPs"
assertTrue ($outcome.Failure -eq "advanced_delivery_full 10 | 50 | 11 | 3 | 5 | 1") "the message must give the limits (10 IPs, 50 domains), what the rule would hold (11 IPs, 3 domains) and what other vendors hold in it (5 IPs, 1 domain)"

# one IP of another vendor's fewer: exactly 10 is within the limit
useRule -ips (@(testIps "198.51.100" 1 4) + @("192.0.2.1", "203.0.113.9")) -domains @("send.example", "ats.send.example", "vendor.example")
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains @("send.example") -ips $ourIps -retire @("203.0.113.9", "203.0.113.10") }
assertTrue ($null -eq $outcome.Failure) "add must accept a change that leaves the rule with exactly 10 IPs"
$update = @($script:SimulationSetCalls)
assertTrue (($update.Count -eq 1) -and ((sortedText $update[0].AddSenderIpRanges) -eq (sortedText (testIps "192.0.2" 2 6))) -and ((sortedText $update[0].RemoveSenderIpRanges) -eq "203.0.113.9")) "a rule left with exactly 10 IPs must get our missing IPs and lose our retired one"

# 23 domains of another vendor's and 2 of ours: our other 26 would make 51
$vendorDomains = @(1..23 | ForEach-Object { "vendor$_.example" })
$oursListed = @("sender1.example", "ats.sender1.example")
useRule -ips @("198.51.100.9", "192.0.2.1") -domains ($vendorDomains + $oursListed)
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains $senderDomains -ips @("192.0.2.1") }
assertTrue (($script:SimulationSetCalls.Count + $script:SimulationNewCalls.Count) -eq 0) "add must not change a rule it would leave with 51 domains, not even with a first batch"
assertTrue ("$($outcome.Failure)".StartsWith("advanced_delivery_full")) "add must fail the step with advanced_delivery_full when the rule would hold more than 50 domains"
assertTrue ($outcome.Failure -eq "advanced_delivery_full 10 | 50 | 2 | 51 | 1 | 23") "the message must give the limits (10 IPs, 50 domains), what the rule would hold (2 IPs, 51 domains) and what other vendors hold in it (1 IP, 23 domains)"

# one domain of another vendor's fewer: exactly 50 is within the limit
useRule -ips @("198.51.100.9", "192.0.2.1") -domains (@($vendorDomains | Select-Object -First 22) + $oursListed)
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains $senderDomains -ips @("192.0.2.1") }
assertTrue ($null -eq $outcome.Failure) "add must accept a change that leaves the rule with exactly 50 domains"
$sent = @($script:SimulationSetCalls | ForEach-Object { $_.AddDomains } | Where-Object { $_ })
$missing = @($simulationDomains | Where-Object { $_ -notin $oursListed })
assertTrue (($sent.Count -eq 26) -and ((sortedText $sent) -eq (sortedText $missing))) "a rule left with exactly 50 domains must get our 26 missing domains, once"
assertTrue ((largestDomainBatch) -le 20) "a rule filled to 50 domains must still get at most 20 in one call"

# A new rule holds only ours. Nothing is created for one that cannot be
# written, not even the policy it would go in.
$script:Simulation = $null
$script:Policy = $null
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains @("send.example") -ips (testIps "192.0.2" 1 11) }
assertTrue (($script:Calls.Count + $script:SimulationSetCalls.Count) -eq 0) "add must not create a rule with 11 IPs, nor the policy for it"
assertTrue ($outcome.Failure -eq "advanced_delivery_full 10 | 50 | 11 | 2 | 0 | 0") "a new rule with 11 of our IPs must fail with advanced_delivery_full and its counts, none of them another vendor's"

$manySenders = @(1..26 | ForEach-Object { "sender$_.example" })
$script:Simulation = $null
$script:Policy = $null
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains $manySenders -ips @("192.0.2.1") }
assertTrue (($script:Calls.Count + $script:SimulationSetCalls.Count) -eq 0) "add must not create a rule with 52 domains, nor the policy for it"
assertTrue ($outcome.Failure -eq "advanced_delivery_full 10 | 50 | 1 | 52 | 0 | 0") "a new rule with 52 of our domains must fail with advanced_delivery_full and its counts, none of them another vendor's"

$script:Simulation = $null
resetCalls
$outcome = outcomeOf { addAdvancedDeliverySettings -emailDomains @($manySenders | Select-Object -First 25) -ips (testIps "192.0.2" 1 10) }
assertTrue ($null -eq $outcome.Failure) "add must create a rule with exactly 10 IPs and 50 domains"
$created = @($script:SimulationNewCalls)
$sent = @($created | ForEach-Object { $_.Domains }) + @($script:SimulationSetCalls | ForEach-Object { $_.AddDomains }) | Where-Object { $_ }
assertTrue (($created.Count -eq 1) -and ((valueCount $created[0].SenderIpRanges) -eq 10) -and (@($sent).Count -eq 50)) "a new rule at the limits must get our 10 IPs and 50 domains"

# addDefender hands the retired IPs to both places that allow our IPs
useAllowList @("192.0.2.1", "203.0.113.9")
useRule -ips @("192.0.2.1", "203.0.113.9") -domains @("example.com", "ats.example.com")
resetCalls
addDefender `
    -ips @("192.0.2.1") `
    -emailDomains @("example.com") `
    -retire @("203.0.113.9")
assertTrue ($script:ConnectionSetCalls.Count -eq 1) "addDefender must update the allow list that lists a retired IP"
$change = $script:ConnectionSetCalls[0].Change
assertTrue ((sortedText $change["Remove"]) -eq "203.0.113.9") "addDefender must take the retired IP out of the allow list"
assertTrue (-not $change.Contains("Add")) "add with nothing to add must not pass an empty Add"
assertTrue ($script:SimulationSetCalls.Count -eq 1) "addDefender must update the rule that lists a retired IP"
assertTrue ((sortedText $script:SimulationSetCalls[0].RemoveSenderIpRanges) -eq "203.0.113.9") "addDefender must take the retired IP out of Advanced Delivery"

# Removing takes out only what is ours: the shared rule stays for the other
# vendors, and only what it lists is named
useRule -ips @("192.0.2.1", "203.0.113.9", "198.51.100.9") -domains @("example.com", "ats.example.com", "vendor.example")
resetCalls
removeAdvancedDeliverySettings -emailDomains @("example.com", "other.example") -ips @("192.0.2.1", "192.0.2.2", "203.0.113.9")
assertTrue ($script:SimulationRemoveCalls.Count -eq 0) "remove must not delete a rule another vendor still uses"
assertTrue ($script:SimulationSetCalls.Count -eq 1) "remove must take our entries out of the shared rule"
$removal = $script:SimulationSetCalls[0]
assertTrue ($removal.Identity -eq "simulation-1") "remove must target the existing rule"
assertTrue ((sortedText $removal.RemoveSenderIpRanges) -eq "192.0.2.1,203.0.113.9") "remove must take out our IPs the rule lists, and only those"
assertTrue ((sortedText $removal.RemoveDomains) -eq "ats.example.com,example.com") "remove must take out our simulation domains the rule lists, and only those"
assertTrue (-not (($removal.BoundParameters -contains "AddSenderIpRanges") -or ($removal.BoundParameters -contains "AddDomains"))) "remove must add nothing"
assertTrue ($removal.ErrorAction -eq "Stop") "a rule that cannot be changed must stop the step, not report success"

useRule -ips @("192.0.2.1", "198.51.100.9") -domains @("vendor.example")
resetCalls
removeAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1")
assertTrue ($script:SimulationSetCalls.Count -eq 1) "remove must take our IP out of a rule that lists none of our domains"
assertTrue ((sortedText $script:SimulationSetCalls[0].RemoveSenderIpRanges) -eq "192.0.2.1") "remove must take out our IP"
assertTrue (-not ($script:SimulationSetCalls[0].BoundParameters -contains "RemoveDomains")) "remove must not pass a list with nothing in it"

# Microsoft refuses a rule left with no IP, or with no domain (measured on a
# test tenant, 2026-12-19). When every IP in the rule is ours and another
# vendor's domains would be all that is left, or the other way round, our
# entries cannot come out and the rule is not ours to delete. Those entries
# match nothing on their own (Microsoft needs an IP and a domain), so nothing
# is changed: the step says which entries keep the rule, and does not fail.
useRule -ips @("192.0.2.1", "203.0.113.9") -domains @("send.example", "ats.send.example", "vendor.example", "other-vendor.example")
resetCalls
$outcome = outcomeOf { removeAdvancedDeliverySettings -emailDomains @("send.example") -ips @("192.0.2.1", "192.0.2.2", "203.0.113.9") }
assertTrue ($null -eq $outcome.Failure) "remove must not fail the step over a rule only another vendor's domains would be left in"
assertTrue (($script:SimulationSetCalls.Count + $script:SimulationRemoveCalls.Count) -eq 0) "remove must not leave a rule with no IP, nor delete another vendor's domains"
$named = @(namedIn $outcome.Shown "advanced_delivery_cannot_keep")
assertTrue (($named.Count -eq 2) -and ((sortedText $named) -eq "other-vendor.example,vendor.example")) "remove must say once, with Write-Host, which of another vendor's domains keep the rule"
assertTrue (@($outcome.Shown | Where-Object { $_ -like "removed_*" -or $_ -eq "other_entries_kept" }).Count -eq 0) "remove must not report a removal it did not make"

# every domain in the rule ours, another vendor's IPs would be all that is left
useRule -ips @("192.0.2.1", "198.51.100.9", "198.51.100.10") -domains @("send.example", "ats.send.example")
resetCalls
$outcome = outcomeOf { removeAdvancedDeliverySettings -emailDomains @("send.example") -ips @("192.0.2.1", "203.0.113.9") }
assertTrue ($null -eq $outcome.Failure) "remove must not fail the step over a rule only another vendor's IPs would be left in"
assertTrue (($script:SimulationSetCalls.Count + $script:SimulationRemoveCalls.Count) -eq 0) "remove must not leave a rule with no domain, nor delete another vendor's IPs"
$named = @(namedIn $outcome.Shown "advanced_delivery_cannot_keep")
assertTrue (($named.Count -eq 2) -and ((sortedText $named) -eq (sortedText @("198.51.100.9", "198.51.100.10")))) "remove must say once, with Write-Host, which of another vendor's IPs keep the rule"
assertTrue (@($outcome.Shown | Where-Object { $_ -like "removed_*" -or $_ -eq "other_entries_kept" }).Count -eq 0) "remove must not report a removal it did not make"

useRule -ips @("198.51.100.9") -domains @("vendor.example")
resetCalls
removeAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1")
assertTrue (($script:SimulationSetCalls.Count + $script:SimulationRemoveCalls.Count) -eq 0) "remove must leave alone a rule that lists nothing of ours"

$script:Simulation = $null
resetCalls
removeAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1")
assertTrue (($script:SimulationSetCalls.Count + $script:SimulationRemoveCalls.Count) -eq 0) "remove must change nothing on a tenant without the rule"

# a rule with only our entries is deleted whole, our retired IP included
useRule -ips @("192.0.2.1", "203.0.113.9") -domains @("example.com", "ats.example.com")
resetCalls
removeAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1", "203.0.113.9")
assertTrue ($script:SimulationRemoveCalls.Count -eq 1) "remove must delete a rule that only lists our entries"
assertTrue ($script:SimulationRemoveCalls[0].Identity -eq "simulation-1") "remove must target the existing Advanced Delivery rule"
assertTrue ($script:SimulationRemoveCalls[0].ConfirmGiven -and -not $script:SimulationRemoveCalls[0].Confirm) "remove must be non-interactive after the script-level confirmation"
assertTrue ($script:SimulationRemoveCalls[0].ErrorAction -eq "Stop") "remove errors must propagate instead of being reported as success"
assertTrue ($script:SimulationSetCalls.Count -eq 0) "remove must not empty a rule it deletes"

# the allow list loses only the IPs it is given, and only those it has
useAllowList @("198.51.100.7", "192.0.2.1", "198.51.100.0/24")
resetCalls
removeIpsFromConnectionFilterPolicy -ips @("192.0.2.1", "192.0.2.2")
assertTrue ($script:ConnectionSetCalls.Count -eq 1) "remove must update the allow list that has our IP"
$change = $script:ConnectionSetCalls[0].Change
assertTrue ($change -is [System.Collections.IDictionary]) "remove must change the allow list with Exchange's Remove, never rewrite it whole"
assertTrue ((sortedText $change["Remove"]) -eq "192.0.2.1") "remove must take out only our IPs the allow list has"
assertTrue (-not $change.Contains("Add")) "remove must add nothing"
assertTrue ($script:ConnectionSetCalls[0].ErrorAction -eq "Stop") "an allow list that cannot be changed must stop the step, not report success"

useAllowList @("198.51.100.7")
resetCalls
removeIpsFromConnectionFilterPolicy -ips @("192.0.2.1")
assertTrue ($script:ConnectionSetCalls.Count -eq 0) "remove must not touch an allow list that has none of our IPs"

# removeDefender takes out our current and our retired IPs, from both places
useAllowList @("198.51.100.7", "192.0.2.1", "203.0.113.9")
useRule -ips @("192.0.2.1", "203.0.113.9", "198.51.100.9") -domains @("example.com", "ats.example.com", "vendor.example")
resetCalls
removeDefender `
    -ips @("192.0.2.1") `
    -emailDomains @("example.com") `
    -retire @("203.0.113.9")
assertTrue ($script:ConnectionSetCalls.Count -eq 1) "removeDefender must update the allow list"
assertTrue ((sortedText $script:ConnectionSetCalls[0].Change["Remove"]) -eq "192.0.2.1,203.0.113.9") "removeDefender must take our current and retired IPs out of the allow list"
assertTrue ($script:SimulationSetCalls.Count -eq 1) "removeDefender must keep the rule another vendor uses"
assertTrue ((sortedText $script:SimulationSetCalls[0].RemoveSenderIpRanges) -eq "192.0.2.1,203.0.113.9") "removeDefender must take our current and retired IPs out of Advanced Delivery"

# A check reports what is ours: our missing entries and our retired IPs still
# listed. Another vendor's or the customer's entry is not ours to fix, and a
# check that lists it invites an administrator to delete it.
useAllowList @("198.51.100.7", "192.0.2.1", "203.0.113.9")
$report = (checkIpsInConnectionFilterPolicy -ips @("192.0.2.1", "192.0.2.2") -retire @("203.0.113.9", "203.0.113.10") *>&1) -join "`n"
assertTrue ($report.Contains("192.0.2.2")) "the allow list check must list our missing IP"
assertTrue ($report.Contains("retired_ips_present")) "the allow list check must say a retired IP is still allowed"
assertTrue ($report.Contains("203.0.113.9")) "the allow list check must name the retired IP still allowed"
assertTrue (-not $report.Contains("203.0.113.10")) "the allow list check must not name a retired IP that is gone"
assertTrue (-not $report.Contains("198.51.100.7")) "the allow list check must never list an entry that is not ours"

# "all added" must not be said while a retired IP is still allowed, and must
# be said when nothing of ours is missing or left over
useAllowList @("198.51.100.7", "192.0.2.1", "203.0.113.9")
$report = (checkIpsInConnectionFilterPolicy -ips @("192.0.2.1") -retire @("203.0.113.9") *>&1) -join "`n"
assertTrue ($report.Contains("retired_ips_present") -and $report.Contains("203.0.113.9")) "the allow list check must name a retired IP even when none of ours is missing"
assertTrue (-not $report.Contains("all_ips_added")) "the allow list check must not call the list complete while a retired IP is still allowed"
useAllowList @("198.51.100.7", "192.0.2.1")
$report = (checkIpsInConnectionFilterPolicy -ips @("192.0.2.1") -retire @("203.0.113.9") *>&1) -join "`n"
assertTrue ($report.Contains("all_ips_added")) "the allow list check must say so when our IPs are all there and none retired"

useRule -ips @("192.0.2.1", "198.51.100.9", "203.0.113.9") -domains @("example.com", "vendor.example")
$report = (checkAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1", "192.0.2.2") -retire @("203.0.113.9") *>&1) -join "`n"
assertTrue ($report.Contains("192.0.2.2")) "the Advanced Delivery check must list our missing IP"
assertTrue ($report.Contains("ats.example.com")) "the Advanced Delivery check must list our missing simulation domain"
assertTrue ($report.Contains("retired_ips_present") -and $report.Contains("203.0.113.9")) "the Advanced Delivery check must name the retired IP the rule still lists"
assertTrue (-not ($report.Contains("198.51.100.9") -or $report.Contains("vendor.example"))) "the Advanced Delivery check must never list another vendor's entry"

useRule -ips @("192.0.2.1", "198.51.100.9") -domains @("example.com", "ats.example.com", "vendor.example")
$report = (checkAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1") *>&1) -join "`n"
assertTrue (-not ($report.Contains("198.51.100.9") -or $report.Contains("vendor.example"))) "a rule complete for us must not be reported for another vendor's entries"
assertTrue (-not $report.Contains("retired_ips_present")) "without retired IPs the check must not report any"
assertTrue ($report.Contains("all_ips_up_to_date")) "the Advanced Delivery check must say so when our IPs are all there and none retired"

useRule -ips @("192.0.2.1", "203.0.113.9") -domains @("example.com", "ats.example.com")
$report = (checkAdvancedDeliverySettings -emailDomains @("example.com") -ips @("192.0.2.1") -retire @("203.0.113.9") *>&1) -join "`n"
assertTrue ($report.Contains("retired_ips_present") -and $report.Contains("203.0.113.9")) "the Advanced Delivery check must name a retired IP even when none of ours is missing"
assertTrue (-not $report.Contains("all_ips_up_to_date")) "the Advanced Delivery check must not call the IPs up to date while a retired IP is still listed"

# each check gets the retired IPs: each place lists a different one
useAllowList @("192.0.2.1", "203.0.113.9")
useRule -ips @("192.0.2.1", "203.0.113.11") -domains @("example.com", "ats.example.com")
$report = (checkDefender `
    -ips @("192.0.2.1") `
    -emailDomains @("example.com") `
    -retire @("203.0.113.9", "203.0.113.11") *>&1) -join "`n"
assertTrue ($report.Contains("203.0.113.9")) "checkDefender must give the allow list check the retired IPs"
assertTrue ($report.Contains("203.0.113.11")) "checkDefender must give the Advanced Delivery check the retired IPs"

# Every read stops the step when it fails. A read that returns nothing after
# an error looks like a tenant without the policy or the rule: add would try
# to create a rule the tenant already has, remove and check would report
# nothing there. The step runner then names the step to run again.
$readers = [ordered]@{
    "addIpsToConnectionFilterPolicy" = { useAllowList @("198.51.100.7"); addIpsToConnectionFilterPolicy -ips @("192.0.2.1") }
    "removeIpsFromConnectionFilterPolicy" = { useAllowList @("192.0.2.1"); removeIpsFromConnectionFilterPolicy -ips @("192.0.2.1") }
    "checkIpsInConnectionFilterPolicy" = { useAllowList @("192.0.2.1"); checkIpsInConnectionFilterPolicy -ips @("192.0.2.1") }
    "addAdvancedDeliverySettings on a shared rule" = { useRule -ips @("198.51.100.9") -domains @("vendor.example"); addAdvancedDeliverySettings -emailDomains @("send.example") -ips @("192.0.2.1") }
    # the rule just created is read back for the domains past the first 20
    "addAdvancedDeliverySettings creating the rule" = { $script:Simulation = $null; addAdvancedDeliverySettings -emailDomains $senderDomains -ips @("192.0.2.1") }
    "removeAdvancedDeliverySettings" = { useRule -ips @("192.0.2.1", "198.51.100.9") -domains @("send.example", "vendor.example"); removeAdvancedDeliverySettings -emailDomains @("send.example") -ips @("192.0.2.1") }
    "checkAdvancedDeliverySettings" = { useRule -ips @("192.0.2.1") -domains @("send.example"); checkAdvancedDeliverySettings -emailDomains @("send.example") -ips @("192.0.2.1") }
}
foreach ($reader in $readers.GetEnumerator()) {
    resetCalls
    & $reader.Value *>&1 | Out-Null
    $unstopped = @($script:Reads | Where-Object { $_.ErrorAction -ne "Stop" } | ForEach-Object { $_.Command })
    assertTrue ((@($script:Reads).Count -gt 0) -and ($unstopped.Count -eq 0)) "$($reader.Key) must stop the step when a read fails (-ErrorAction Stop): $($unstopped -join ', ')"
}

# Defender never used the landing page domains: asking for them made every
# Defender script prompt for a list nothing reads
foreach ($command in @("addDefender", "removeDefender", "checkDefender")) {
    assertTrue (-not ((Get-Command $command).Parameters.Keys -contains "landingDomains")) "$command must not take landing page domains: Defender does not use them"
}

# Whether a script works out the retired IPs from the downloaded ones and hands
# them to a command, whatever the variable is called. A call may go on over
# lines ending in a backtick.
function passesRetiredIps {
    param([string]$text, [string]$command, [string]$parameter)
    $variable = [regex]::Match($text, '(\$\w+)\s*=\s*(?:@\()?retiredSenderIps\s+-ips\s+\$ips\b').Groups[1].Value
    if (-not $variable) {
        return $false
    }
    $call = '(?<![\w.-])' + $command + '\s(?:[^\r\n]|`\r?\n)*?' + $parameter + '\s+' + [regex]::Escape($variable) + '\b'
    return $text -match $call
}

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
assertTrue ($whitelist.Contains('utils/defender.ps1')) "whitelist must load Microsoft Defender for Office 365 support"
assertTrue ($whitelist.Contains('addDefender')) "whitelist must apply the working Advanced Delivery configuration"
assertTrue (-not $whitelist.Contains('addSafeUrls')) "whitelist must not add Simulation URLs: they are not needed for email simulations"
assertTrue ($whitelist.Contains('removeSafeUrls')) "whitelist must remove the Simulation URLs earlier versions added"
assertTrue ($whitelist.Contains('addTransportRule -ips $ips')) "whitelist must give the transport rule the downloaded sending IPs"
assertTrue (-not $whitelist.Contains('utils/safe-links.ps1')) "whitelist must not mutate Safe Links DoNotRewriteUrls"
assertTrue (-not $whitelist.Contains('addSafeLinksExclusions')) "whitelist must rely on Advanced Delivery instead of Safe Links exclusions"
assertTrue (-not $whitelist.Contains('defender-endpoint.ps1')) "whitelist must not load the unsupported TiIndicator integration"
assertTrue (-not $whitelist.Contains('connectDefenderEndpoint')) "whitelist must not request an unnecessary Microsoft Graph login"
assertTrue (-not $whitelist.Contains('addDefenderEndpointIndicators')) "whitelist must not call unavailable TiIndicator cmdlets"
assertTrue (-not (Test-Path "$PSScriptRoot/../utils/defender-endpoint.ps1")) "unsupported Defender for Endpoint utility must be removed"
assertTrue (-not (Test-Path "$PSScriptRoot/../_defender-endpoint-add.ps1")) "unsupported Defender for Endpoint command must be removed"

# Our retired IPs are worked out from the downloaded ones: an IP back in that
# list is no longer retired
assertTrue (passesRetiredIps -text $whitelist -command "addDefender" -parameter "-retire") "whitelist must give Defender our retired IPs to take out"
assertTrue (passesRetiredIps -text $whitelist -command "review" -parameter "-retiredIps") "whitelist must show the retired IPs in the plan before changing anything"
$defenderScripts = [ordered]@{
    "_defender-add.ps1" = "addDefender"
    "_defender-check.ps1" = "checkDefender"
    "_defender-remove.ps1" = "removeDefender"
}
foreach ($entry in $defenderScripts.GetEnumerator()) {
    $text = Get-Content -Raw "$PSScriptRoot/../$($entry.Key)"
    assertTrue (passesRetiredIps -text $text -command $entry.Value -parameter "-retire") "$($entry.Key) must give $($entry.Value) our retired IPs"
}

Write-Host "defender tests passed"
