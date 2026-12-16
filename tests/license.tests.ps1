# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.
# Use is subject to the LICENSE file of this repository.

$ErrorActionPreference = "Stop"

function assertTrue {
    param([bool]$condition, [string]$message)
    if (-not $condition) {
        throw $message
    }
}

$root = Resolve-Path "$PSScriptRoot/.."
$notice = "# Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.`n# Use is subject to the LICENSE file of this repository.`n"

$license = Get-Content -Raw "$root/LICENSE"
assertTrue ($license.Contains("Copyright (c) 2024-2026 ATTACK Simulator S.R.L. All rights reserved.")) "LICENSE must name the copyright holder"
assertTrue (-not ($license -match "\bMIT\b")) "the scripts are not MIT licensed"

# a script copied on its own keeps its notice: every one of them carries it
foreach ($script in Get-ChildItem -Path $root -Recurse -Filter *.ps1) {
    $text = (Get-Content -Raw $script.FullName) -replace "`r`n", "`n"
    assertTrue ($text.StartsWith($notice)) "$($script.Name) must start with the copyright notice"
}

$readme = Get-Content -Raw "$root/README.md"
assertTrue (-not $readme.Contains("MIT License")) "the README must not call the scripts MIT licensed"

Write-Host "license tests passed"
