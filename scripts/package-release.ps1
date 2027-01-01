#Requires -Version 5.1
<#
.SYNOPSIS
Packages a self-contained Hoofy Reader release archive (.zip) for Windows.
#>
[CmdletBinding()]
param(
    [string]$Version = "0.2.0",
    [string]$OutDir = "",
    [switch]$Build
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$CleanVersion = $Version.TrimStart("v")
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $Root "dist"
}

$ProcArch = if ($env:PROCESSOR_ARCHITECTURE) { $env:PROCESSOR_ARCHITECTURE.ToUpperInvariant() } else { "AMD64" }
$Arch = switch ($ProcArch) {
    "ARM64" { "arm64" }
    default { "x86_64" }
}

$Bin = Join-Path $Root "target\hoofy-reader.exe"
if ($Build -or -not (Test-Path $Bin)) {
    New-Item -ItemType Directory -Force -Path (Join-Path $Root "target") | Out-Null
    & (Join-Path $Root "scripts\dev-env.ps1") build hoofy.desktop.main --release -o $Bin
    if ($LASTEXITCODE -ne 0) {
        throw "blood build failed with exit code $LASTEXITCODE"
    }
}

$PdfiumDir = if ($env:HOOFY_PDFIUM_DIR) { $env:HOOFY_PDFIUM_DIR } else { Join-Path $Root "vendor\pdfium" }
$PdfiumDll = Join-Path $PdfiumDir "bin\pdfium.dll"
if (-not (Test-Path $PdfiumDll)) {
    throw "pdfium.dll not found at $PdfiumDll (run scripts\fetch-pdfium.ps1 first)"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$ArchiveName = "hoofy-reader-$CleanVersion-windows-$Arch.zip"
$ArchivePath = Join-Path $OutDir $ArchiveName
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hoofy-pkg-" + [System.Guid]::NewGuid().ToString("N"))
$Stage = Join-Path $Tmp "hoofy-reader-$CleanVersion-windows-$Arch"
New-Item -ItemType Directory -Force -Path $Stage | Out-Null

try {
    Copy-Item -Force $Bin (Join-Path $Stage "hoofy-reader.exe")
    Copy-Item -Force $PdfiumDll (Join-Path $Stage "pdfium.dll")
    if (Test-Path (Join-Path $Root "share\hoofy-reader.ico")) {
        Copy-Item -Force (Join-Path $Root "share\hoofy-reader.ico") (Join-Path $Stage "hoofy-reader.ico")
    }
    if (Test-Path (Join-Path $Root "LICENSE")) {
        Copy-Item -Force (Join-Path $Root "LICENSE") (Join-Path $Stage "LICENSE")
    }

    if (Test-Path $ArchivePath) { Remove-Item -Force $ArchivePath }
    Compress-Archive -Path (Join-Path $Stage "*") -DestinationPath $ArchivePath -CompressionLevel Optimal

    $Hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $ArchivePath).Hash.ToLowerInvariant()
    Write-Host "Packaged: $ArchivePath"
    Write-Host "$Hash  $ArchiveName"
} finally {
    if (Test-Path $Tmp) { Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue }
}
