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

# t returns the key and the values a message shows
function t {
    param([string]$key, $params)
    $values = @($params) -join " | "
    if (-not $values) {
        return $key
    }
    return "$key $values"
}

# What reaches the screen and when each step ran, in one list: a failure must
# be told as it happens, not only at the end
$script:Log = @()

function Write-Host {
    param([Parameter(Position = 0, ValueFromPipeline = $true)]$Object, $ForegroundColor, $BackgroundColor, [switch]$NoNewline, $Separator)
    process {
        $script:Log += "$Object"
    }
}

# what a step writes is shown on the screen, through Out-Host or Write-Host
function Out-Host {
    param([Parameter(ValueFromPipeline = $true)]$InputObject, [switch]$Paging)
    process {
        $script:Log += "$InputObject"
    }
}

# where a line is in the log, -1 when it is not there
function logIndex {
    param([string]$line)
    return [array]::IndexOf($script:Log, $line)
}

. "$PSScriptRoot/../utils/steps.ps1"

# A passing Microsoft network error in one step stopped the whole run: each
# step must run whatever happened to the one before
$failed = @(invokeSteps -steps ([ordered]@{
    "Allowed senders" = { $script:Log += "ran Allowed senders" }
    "Transport rule" = { $script:Log += "ran Transport rule"; throw "connection reset" }
    "Safe senders" = { $script:Log += "ran Safe senders"; "a value a step wrote" }
    "Defender" = { $script:Log += "ran Defender"; Get-Item "$PSScriptRoot/missing.file" -ErrorAction Stop }
    "Safe URLs" = { $script:Log += "ran Safe URLs" }
}))

$ran = @($script:Log | Where-Object { $_ -like "ran *" })
assertTrue (($ran -join ",") -eq "ran Allowed senders,ran Transport rule,ran Safe senders,ran Defender,ran Safe URLs") "every step must run, in order, also after one fails"
assertTrue (($failed -join ",") -eq "Transport rule,Defender") "invokeSteps must return the names of the failed steps, in order"
assertTrue (-not ($failed -contains "a value a step wrote")) "what a step writes must not be taken for a failed step"
# before the steps were split, what a step wrote was on the screen: it stays there
$shown = logIndex "a value a step wrote"
assertTrue ($shown -gt (logIndex "ran Safe senders") -and $shown -lt (logIndex "ran Defender")) "what a step writes must reach the screen, as the step runs"

$transportFailure = logIndex "step_failed Transport rule | connection reset"
assertTrue ($transportFailure -ge 0) "a failed step must be told with its name and the error"
assertTrue ($transportFailure -lt (logIndex "ran Safe senders")) "a failure must be told as it happens, before the next step runs"
$defenderFailure = @($script:Log | Where-Object { $_ -like "step_failed Defender | ?*" })
assertTrue ($defenderFailure.Count -eq 1) "a cmdlet error must fail its step like a thrown one"

$summary = logIndex "steps_failed Transport rule, Defender"
assertTrue ($summary -gt (logIndex "ran Safe URLs")) "the end must name every failed step, after the last step ran"
assertTrue ((logIndex "run_again") -gt $summary) "the end must ask to run the script again after naming the failed steps"
assertTrue ((logIndex "done_wait") -lt 0) "a run with a failed step must not say it is done"

$script:Log = @()
$failed = @(invokeSteps -steps ([ordered]@{
    "Allowed senders" = { $script:Log += "ran Allowed senders" }
    "Safe senders" = { $script:Log += "ran Safe senders" }
}))
assertTrue ($failed.Count -eq 0) "a run where every step succeeds must return no failed step"
assertTrue ((logIndex "done_wait") -gt (logIndex "ran Safe senders")) "a run where every step succeeds must say it is done, at the end"
assertTrue (@($script:Log | Where-Object { $_ -like "steps_failed*" -or $_ -eq "run_again" }).Count -eq 0) "a run where every step succeeds must not ask to run again"

$whitelist = Get-Content -Raw "$PSScriptRoot/../whitelist.ps1"
assertTrue ($whitelist.Contains('utils/steps.ps1')) "whitelist must load the step runner"
assertTrue ($whitelist.Contains('invokeSteps')) "whitelist must run its steps one by one, so one failure does not stop the rest"
assertTrue (-not ($whitelist -match '\btry\s*\{')) "whitelist must not stop every step at the first error"
assertTrue (-not $whitelist.Contains('error_occurred')) "whitelist must name the failed steps instead of a general error"
$sources = (Get-ChildItem "$PSScriptRoot/../utils" -Filter *.ps1 | ForEach-Object { Get-Content -Raw $_.FullName }) -join "`n"
assertTrue (-not $sources.Contains('error_occurred')) "the text of a message nothing shows any more must be removed"

Remove-Item function:Write-Host, function:Out-Host
Write-Host "steps tests passed"
