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

# a list as one text in a fixed order
function sortedText {
    param($values)
    return (@($values | Where-Object { $_ }) | Sort-Object) -join ","
}

. "$PSScriptRoot/../utils/i18n.ps1"

$root = (Resolve-Path "$PSScriptRoot/..").Path
$english = $script:Translations["en"]

assertTrue ((sortedText $script:Translations.Keys) -eq "de,el,en,es,fr,ro") "the scripts must speak English, Spanish, Romanian, Greek, French and German"

# Every language has a text for every message, and none for a message that
# does not exist: a key missing in one language shows the English text there,
# and a key only one language has is a text nobody sees
foreach ($language in @("es", "ro", "el", "fr", "de")) {
    $keys = @($script:Translations[$language].Keys)
    $missing = @($english.Keys | Where-Object { $_ -notin $keys } | Sort-Object)
    $extra = @($keys | Where-Object { -not $english.ContainsKey($_) } | Sort-Object)
    assertTrue (($missing.Count + $extra.Count) -eq 0) "$language must have a text for the same messages as English; missing: $($missing -join ', '); extra: $($extra -join ', ')"
}

# The code is every script outside the tests. What it uses is read from its
# syntax tree, so a key named only in a comment does not count. The
# translation table itself is left out: its keys are what is checked.
$testsDirectory = Join-Path $root "tests"
$sources = @(Get-ChildItem -Path $root -Recurse -Filter *.ps1 | Where-Object { $_.DirectoryName -ne $testsDirectory })
assertTrue (@($sources | Where-Object { $_.Name -eq "i18n.ps1" }).Count -eq 1) "the code read must include i18n.ps1, whose own code shows texts too"

$constants = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$shownKeys = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$tables = 0
foreach ($source in $sources) {
    $tokens = $null
    $errors = $null
    $syntax = [System.Management.Automation.Language.Parser]::ParseFile($source.FullName, [ref]$tokens, [ref]$errors)
    assertTrue ($errors.Count -eq 0) "$($source.Name) must parse"

    $table = @($syntax.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.AssignmentStatementAst] -and $node.Left.Extent.Text -eq '$script:Translations'
    }, $true))
    $tables += $table.Count
    foreach ($constant in $syntax.FindAll({ param($node) $node -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true)) {
        $inTable = @($table | Where-Object { $constant.Extent.StartOffset -ge $_.Extent.StartOffset -and $constant.Extent.EndOffset -le $_.Extent.EndOffset }).Count -gt 0
        if (-not $inTable) {
            [void]$constants.Add($constant.Value)
        }
    }

    # t "<key>": the messages the code shows
    $calls = $syntax.FindAll({
        param($node)
        $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq "t" -and
            $node.CommandElements.Count -gt 1 -and $node.CommandElements[1] -is [System.Management.Automation.Language.StringConstantExpressionAst]
    }, $true)
    foreach ($call in $calls) {
        [void]$shownKeys.Add($call.CommandElements[1].Value)
    }
}
assertTrue ($tables -eq 1) "the translations must be one table, so its keys are told apart from the code that uses them"

# A text the code never shows is kept up to date in six languages for nothing
$unused = @($english.Keys | Where-Object { -not $constants.Contains($_) } | Sort-Object)
assertTrue ($unused.Count -eq 0) "every English text must be used by the code; unused: $($unused -join ', ')"

# t shows the key itself when a message has no text: an administrator would
# read advanced_delivery_full instead of a sentence
$untranslated = @($shownKeys | Where-Object { -not $english.ContainsKey($_) } | Sort-Object)
assertTrue ($untranslated.Count -eq 0) "every message the code shows must have an English text; missing: $($untranslated -join ', ')"

# The two messages about the shared Advanced Delivery rule show their values
# in every language: the limits, what the rule would hold and what other
# vendors hold in it; and the entries that keep a rule ours cannot leave
foreach ($language in $script:Translations.Keys) {
    $full = "$($script:Translations[$language]['advanced_delivery_full'])"
    $absent = @(0..5 | Where-Object { -not $full.Contains("{$_}") })
    assertTrue ($absent.Count -eq 0) "$language advanced_delivery_full must show all six values, {0} to {5}"
    $cannotKeep = "$($script:Translations[$language]['advanced_delivery_cannot_keep'])"
    assertTrue ($cannotKeep.Contains("{0}")) "$language advanced_delivery_cannot_keep must name the entries that keep the rule"
}

# Microsoft 365 Defender is a name Microsoft no longer uses: the scripts call
# the product whose settings they change Microsoft Defender for Office 365
foreach ($language in $script:Translations.Keys) {
    $retired = @($script:Translations[$language].GetEnumerator() | Where-Object { "$($_.Value)".Contains("Microsoft 365 Defender") } | ForEach-Object { $_.Key } | Sort-Object)
    assertTrue ($retired.Count -eq 0) "$language must not call the product Microsoft 365 Defender: $($retired -join ', ')"
}
$readme = Get-Content -Raw "$root/README.md"
assertTrue (-not $readme.Contains("Microsoft 365 Defender")) "the README must not call the product Microsoft 365 Defender"
foreach ($key in @("adding_defender_settings", "removing_defender_settings", "checking_defender_settings", "step_defender")) {
    assertTrue ("$($english[$key])".Contains("Microsoft Defender for Office 365")) "English $key must name Microsoft Defender for Office 365"
}

Write-Host "i18n tests passed"
