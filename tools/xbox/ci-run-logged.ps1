# SPDX-FileCopyrightText: Copyright 2026 Jadyx Project
# SPDX-License-Identifier: GPL-3.0-or-later
#
# CI helper: runs a cmd.exe command line, keeps its full output in a log file, and on failure turns
# the compiler, linker and CMake errors into one GitHub annotation. Annotations can be read through
# the checks API without access to the raw job log.
#
#   pwsh tools/xbox/ci-run-logged.ps1 -Log build.log -Command "tools\xbox\build-env.bat cmake ..."

param(
    [Parameter(Mandatory)] [string] $Command,
    [Parameter(Mandatory)] [string] $Log,
    [int] $MaxLines = 60
)

cmd /c "$Command 2>&1" | Tee-Object -FilePath $Log
$code = $LASTEXITCODE
if ($code -eq 0) { exit 0 }

$pattern = '(error C\d+|error LNK\d+|fatal error|: error:|error MSB\d+|CMake Error|ninja: build stopped)'
$lines = Select-String -Path $Log -Pattern $pattern |
    ForEach-Object { $_.Line.Trim() } |
    Select-Object -Unique |
    Select-Object -First $MaxLines

if (-not $lines) {
    # No recognisable error line: report the tail of the log instead.
    $lines = Get-Content $Log -Tail 40
}

# Workflow commands need %, CR and LF escaped; one annotation carries every line.
$escaped = ($lines | ForEach-Object { $_ -replace '%', '%25' -replace "`r", '' }) -join '%0A'
Write-Output "::error title=$(Split-Path $Log -Leaf) failed (exit $code)::$escaped"
exit $code
