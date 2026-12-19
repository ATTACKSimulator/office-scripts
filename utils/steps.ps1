# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

# Runs whitelist.ps1's steps one after the other. A step that fails (a
# Microsoft 365 call can fail on a passing network error) does not stop the
# ones after it: each step sets one part of the tenant on its own. The steps
# are safe to repeat, so the end says which ones did not finish and to run the
# script again. Returns the names of the steps that failed.
function invokeSteps {
    param (
        # display name => scriptblock, in the order to run
        [Parameter(Mandatory=$true)]
        [System.Collections.Specialized.OrderedDictionary]$steps
    )

    $failed = @()
    foreach ($step in $steps.GetEnumerator()) {
        try {
            # what a step writes stays on screen, as before, and out of the result
            & $step.Value | Out-Host
        } catch {
            $failed += $step.Key
            Write-Host (t "step_failed" @($step.Key, $_.Exception.Message)) -ForegroundColor red
        }
    }

    if ($failed.Count -eq 0) {
        Write-Host (t "done_wait") -ForegroundColor green
    } else {
        Write-Host (t "steps_failed" ($failed -join ", ")) -ForegroundColor red
        Write-Host (t "run_again") -ForegroundColor yellow
    }
    return $failed
}
