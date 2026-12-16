# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

function prompt {
    param(
        [string]$message
    )
    Write-Host $message
    Write-Host (t "continue_prompt") -ForegroundColor Magenta
    $response = Read-Host
    if ($response -ne '' -and $response -ne 'Y' -and $response -ne 'y') {
        Write-Host (t "script_stopped") -ForegroundColor Red
        exit
    }
}