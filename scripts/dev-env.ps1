#Requires -Version 5.1
<#
.SYNOPSIS
Runs Blood commands on Windows (check, test, build) with Blood 0.0.22 and copies
pdfium.dll alongside the compiled hoofy-reader.exe when building.
#>
[CmdletBinding()]
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$BloodArgs
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot

$BloodCmd = $env:BLOOD_BIN
if ([string]::IsNullOrWhiteSpace($BloodCmd)) {
    $Found = Get-Command blood.exe -ErrorAction SilentlyContinue
    if ($Found) {
        $BloodCmd = $Found.Source
    } elseif (Test-Path (Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe")) {
        $BloodCmd = Join-Path $env:LOCALAPPDATA "Programs\Blood\bin\blood.exe"
    } elseif (Test-Path (Join-Path $env:USERPROFILE ".blood\bin\blood.exe")) {
        $BloodCmd = Join-Path $env:USERPROFILE ".blood\bin\blood.exe"
    } else {
        throw "blood.exe 0.0.22 not found (set BLOOD_BIN or add blood.exe to PATH)"
    }
}

Push-Location $Root
try {
    # Ensure vendor\pdfium\bin is on PATH so `blood test` native binaries load pdfium.dll
    $PdfiumBinDir = Join-Path $Root "vendor\pdfium\bin"
    if ((Test-Path $PdfiumBinDir) -and (($env:PATH -split ";") -notcontains $PdfiumBinDir)) {
        $env:PATH = "$PdfiumBinDir;$env:PATH"
    }

    & $BloodCmd @BloodArgs
    $Code = $LASTEXITCODE
    if ($Code -ne 0) {
        exit $Code
    }

    # If this was a build command with `-o <out>`, ensure pdfium.dll sits next to the .exe
    if ($BloodArgs.Count -gt 0 -and $BloodArgs[0] -eq "build") {
        $PdfiumDll = Join-Path $Root "vendor\pdfium\bin\pdfium.dll"
        if (Test-Path $PdfiumDll) {
            for ($i = 0; $i -lt $BloodArgs.Count - 1; $i++) {
                if ($BloodArgs[$i] -eq "-o") {
                    $OutExe = $BloodArgs[$i + 1]
                    $OutDir = Split-Path -Parent (Resolve-Path -LiteralPath $OutExe -ErrorAction SilentlyContinue)
                    if ($OutDir -and (Test-Path $OutDir)) {
                        Copy-Item -Force $PdfiumDll (Join-Path $OutDir "pdfium.dll")
                    }
                    break
                }
            }
        }
    }
} finally {
    Pop-Location
}
