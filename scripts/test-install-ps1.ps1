#Requires -Version 5.1
<#
.SYNOPSIS
End-to-end sandbox self-test for install.ps1 on Windows.
#>
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hoofy-ps1-test-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
    $ArchiveName = "hoofy-reader-0.2.0-windows-x86_64.zip"
    $Stage = Join-Path $Tmp "stage"
    New-Item -ItemType Directory -Force -Path $Stage | Out-Null
    Set-Content -Path (Join-Path $Stage "hoofy-reader.exe") -Value "fake-exe"
    Set-Content -Path (Join-Path $Stage "pdfium.dll") -Value "fake-pdfium"
    Set-Content -Path (Join-Path $Stage "hoofy-reader.ico") -Value "fake-ico"
    Set-Content -Path (Join-Path $Stage "LICENSE") -Value "MIT"

    $ZipPath = Join-Path $Tmp $ArchiveName
    Compress-Archive -Path (Join-Path $Stage "*") -DestinationPath $ZipPath -Force

    $GoodHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $ZipPath).Hash.ToLowerInvariant()
    $GoodSums = Join-Path $Tmp "SHA256SUMS.txt"
    $BadSums = Join-Path $Tmp "BADSUMS.txt"
    Set-Content -Path $GoodSums -Value "$GoodHash  $ArchiveName"
    Set-Content -Path $BadSums -Value "0000000000000000000000000000000000000000000000000000000000000000  $ArchiveName"

    $InstallDir = Join-Path $Tmp "install-root"

    # 1. Tampered checksum MUST fail
    $FailedAsExpected = $false
    try {
        & (Join-Path $Root "install.ps1") -LocalArchive $ZipPath -LocalChecksums $BadSums -InstallDir $InstallDir -NoPath -NoShortcut -NoRegistry
    } catch {
        $FailedAsExpected = $true
    }
    if (-not $FailedAsExpected) {
        throw "FAIL: tampered checksum was unexpectedly accepted"
    }

    # 2. Valid install MUST succeed
    & (Join-Path $Root "install.ps1") -LocalArchive $ZipPath -LocalChecksums $GoodSums -InstallDir $InstallDir -NoPath -NoShortcut -NoRegistry
    foreach ($f in @("hoofy-reader.exe", "pdfium.dll", "hoofy-reader.ico", "LICENSE")) {
        if (-not (Test-Path -LiteralPath (Join-Path $InstallDir $f))) {
            throw "FAIL: missing installed file $f"
        }
    }

    # 3. Clean uninstall MUST remove install dir
    & (Join-Path $Root "install.ps1") -InstallDir $InstallDir -Uninstall -NoPath -NoShortcut -NoRegistry
    if (Test-Path -LiteralPath $InstallDir) {
        throw "FAIL: uninstall did not remove $InstallDir"
    }

    # 4. Piped Invoke-Expression (`irm ... | iex`) MUST work in both PowerShell 7 and Windows PowerShell 5.1
    $IexDir = Join-Path $Tmp "iex-install-root"
    $ScriptText = Get-Content -LiteralPath (Join-Path $Root "install.ps1") -Raw
    $OldArchive = $env:HOOFY_LOCAL_ARCHIVE
    $OldSums = $env:HOOFY_LOCAL_CHECKSUMS
    $OldDir = $env:HOOFY_INSTALL_DIR
    $OldNoPath = $env:HOOFY_NO_PATH
    $OldNoSc = $env:HOOFY_NO_SHORTCUT
    $OldNoReg = $env:HOOFY_NO_REGISTRY
    $OldUninst = $env:HOOFY_UNINSTALL
    try {
        $env:HOOFY_LOCAL_ARCHIVE = $ZipPath
        $env:HOOFY_LOCAL_CHECKSUMS = $GoodSums
        $env:HOOFY_INSTALL_DIR = $IexDir
        $env:HOOFY_NO_PATH = "1"
        $env:HOOFY_NO_SHORTCUT = "1"
        $env:HOOFY_NO_REGISTRY = "1"
        $env:HOOFY_UNINSTALL = "0"
        $ScriptText | Invoke-Expression
        if (-not (Test-Path -LiteralPath (Join-Path $IexDir "hoofy-reader.exe"))) {
            throw "FAIL: iex install did not copy hoofy-reader.exe"
        }
        if (Get-Command powershell.exe -ErrorAction SilentlyContinue) {
            $Ps51Dir = Join-Path $Tmp "iex-ps51-root"
            $env:HOOFY_INSTALL_DIR = $Ps51Dir
            $Cmd = "Get-Content -LiteralPath '$((Join-Path $Root 'install.ps1'))' -Raw | Invoke-Expression"
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $Cmd
            if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $Ps51Dir "hoofy-reader.exe"))) {
                throw "FAIL: Windows PowerShell 5.1 iex install failed"
            }
        }
    } finally {
        $env:HOOFY_LOCAL_ARCHIVE = $OldArchive
        $env:HOOFY_LOCAL_CHECKSUMS = $OldSums
        $env:HOOFY_INSTALL_DIR = $OldDir
        $env:HOOFY_NO_PATH = $OldNoPath
        $env:HOOFY_NO_SHORTCUT = $OldNoSc
        $env:HOOFY_NO_REGISTRY = $OldNoReg
        $env:HOOFY_UNINSTALL = $OldUninst
    }

    Write-Host "PASS: install.ps1 self-test (Windows)"
} finally {
    if (Test-Path -LiteralPath $Tmp) { Remove-Item -Recurse -Force -LiteralPath $Tmp -ErrorAction SilentlyContinue }
}
