#Requires -Version 5.1
<#
.SYNOPSIS
Downloads prebuilt Apache-2.0 PDFium binaries for Windows into vendor/pdfium/
and mirrors them into pkg/doc.pdf/vendor/pdfium/ for native Blood FFI linking.
#>
[CmdletBinding()]
param(
    [string]$Arch = ""
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$Dest = if ($env:HOOFY_PDFIUM_DIR) { $env:HOOFY_PDFIUM_DIR } else { Join-Path $Root "vendor\pdfium" }
$PkgDest = Join-Path $Root "pkg\doc.pdf\vendor\pdfium"

function Sync-IntoPkg {
    if (-not (Test-Path (Join-Path $Dest "lib\pdfium.lib")) -and (Test-Path (Join-Path $Dest "lib\pdfium.dll.lib"))) {
        Copy-Item -Force (Join-Path $Dest "lib\pdfium.dll.lib") (Join-Path $Dest "lib\pdfium.lib")
    }
    $PkgParent = Split-Path -Parent $PkgDest
    New-Item -ItemType Directory -Force -Path $PkgParent | Out-Null
    if (Test-Path $PkgDest) { Remove-Item -Recurse -Force $PkgDest }
    New-Item -ItemType Directory -Force -Path (Join-Path $PkgDest "include") | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $PkgDest "lib") | Out-Null
    Copy-Item -Recurse -Force (Join-Path $Dest "include\*") (Join-Path $PkgDest "include")
    Copy-Item -Recurse -Force (Join-Path $Dest "lib\*") (Join-Path $PkgDest "lib")
}

if ((Test-Path (Join-Path $Dest "include\fpdfview.h")) -and
    ((Test-Path (Join-Path $Dest "lib\pdfium.lib")) -or (Test-Path (Join-Path $Dest "lib\pdfium.dll.lib")))) {
    Sync-IntoPkg
    Write-Host "PDFium already present at $Dest"
    exit 0
}

if ([string]::IsNullOrWhiteSpace($Arch)) {
    $ProcArch = if ($env:PROCESSOR_ARCHITECTURE) { $env:PROCESSOR_ARCHITECTURE.ToUpperInvariant() } else { "AMD64" }
    switch ($ProcArch) {
        "ARM64" { $Arch = "arm64" }
        default { $Arch = "x64" }
    }
}

$Asset = "pdfium-win-$Arch.tgz"
$Url = "https://github.com/bblanchon/pdfium-binaries/releases/latest/download/$Asset"
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hoofy-pdfium-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
    $TarPath = Join-Path $Tmp $Asset
    Write-Host "Fetching $Url ..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $Url -OutFile $TarPath -UseBasicParsing

    New-Item -ItemType Directory -Force -Path $Dest | Out-Null
    $SysTar = Join-Path $env:SystemRoot "System32\tar.exe"
    if (-not (Test-Path $SysTar)) { $SysTar = "tar.exe" }
    & $SysTar -xzf $TarPath -C $Dest
    if ($LASTEXITCODE -ne 0) {
        throw "tar.exe failed to extract $Asset"
    }

    Sync-IntoPkg
    Write-Host "Installed PDFium ($Asset) into $Dest"
} finally {
    if (Test-Path $Tmp) { Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue }
}
