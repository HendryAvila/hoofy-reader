# Compatible with Windows PowerShell 5.1 and PowerShell 7+ (both `irm ... | iex` and direct invocation).
<#
.SYNOPSIS
Hoofy Reader - One-command installer for Windows 10/11 (no administrator rights required).

.EXAMPLE
irm https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.ps1 | iex

.EXAMPLE
$env:HOOFY_UNINSTALL="1"; irm https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.ps1 | iex
#>

$Version = if ($env:HOOFY_VERSION) { $env:HOOFY_VERSION } else { "latest" }
$Repo = if ($env:HOOFY_REPO) { $env:HOOFY_REPO } else { "HendryAvila/hoofy-reader" }
$InstallDir = if ($env:HOOFY_INSTALL_DIR) { $env:HOOFY_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA "Programs\Hoofy Reader" }
$LocalArchive = if ($env:HOOFY_LOCAL_ARCHIVE) { $env:HOOFY_LOCAL_ARCHIVE } else { "" }
$LocalChecksums = if ($env:HOOFY_LOCAL_CHECKSUMS) { $env:HOOFY_LOCAL_CHECKSUMS } else { "" }
$NoPath = ($env:HOOFY_NO_PATH -eq "1")
$NoShortcut = ($env:HOOFY_NO_SHORTCUT -eq "1")
$NoRegistry = ($env:HOOFY_NO_REGISTRY -eq "1")
$Uninstall = ($env:HOOFY_UNINSTALL -eq "1")

# Parse optional CLI arguments when invoked directly (`./install.ps1 -LocalArchive ...`)
for ($ai = 0; $ai -lt $args.Count; $ai++) {
    $tok = [string]$args[$ai]
    switch -Regex ($tok) {
        '^-Version$'        { if ($ai + 1 -lt $args.Count) { $ai++; $Version = [string]$args[$ai] } }
        '^-Repo$'           { if ($ai + 1 -lt $args.Count) { $ai++; $Repo = [string]$args[$ai] } }
        '^-InstallDir$'     { if ($ai + 1 -lt $args.Count) { $ai++; $InstallDir = [string]$args[$ai] } }
        '^-LocalArchive$'   { if ($ai + 1 -lt $args.Count) { $ai++; $LocalArchive = [string]$args[$ai] } }
        '^-LocalChecksums$' { if ($ai + 1 -lt $args.Count) { $ai++; $LocalChecksums = [string]$args[$ai] } }
        '^-NoPath$'         { $NoPath = $true }
        '^-NoShortcut$'     { $NoShortcut = $true }
        '^-NoRegistry$'     { $NoRegistry = $true }
        '^-Uninstall$'      { $Uninstall = $true }
        default             { throw "Unknown option: $tok" }
    }
}

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$StartMenuShortcut = Join-Path ([Environment]::GetFolderPath("Programs")) "Hoofy Reader.lnk"
$UninstallRegPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\HoofyReader"
$ProtocolRegPath = "HKCU:\Software\Classes\hoofy"

function Remove-FromUserPath([string]$Dir) {
    $Current = [Environment]::GetEnvironmentVariable("Path", "User")
    if ([string]::IsNullOrWhiteSpace($Current)) { return }
    $NormTarget = $Dir.TrimEnd("\")
    $Parts = $Current -split ";" | Where-Object {
        -not [string]::IsNullOrWhiteSpace($_) -and ($_.TrimEnd("\") -ine $NormTarget)
    }
    [Environment]::SetEnvironmentVariable("Path", ($Parts -join ";"), "User")
}

function Add-ToUserPath([string]$Dir) {
    $Current = [Environment]::GetEnvironmentVariable("Path", "User")
    $NormTarget = $Dir.TrimEnd("\")
    $Parts = @()
    if (-not [string]::IsNullOrWhiteSpace($Current)) {
        $Parts = @($Current -split ";" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    }
    $Exists = $false
    foreach ($p in $Parts) {
        if ($p.TrimEnd("\") -ieq $NormTarget) { $Exists = $true; break }
    }
    if (-not $Exists) {
        $NewPath = ($Parts + $Dir) -join ";"
        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    }
    if (($env:Path -split ";") -notcontains $Dir) {
        $env:Path = "$Dir;$env:Path"
    }
}

function Verify-Checksum([string]$FilePath, [string]$SumsPath, [string]$AssetName) {
    if (-not (Test-Path -LiteralPath $SumsPath)) { return }
    $Expected = $null
    foreach ($line in (Get-Content -LiteralPath $SumsPath)) {
        if ($line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') {
            if ($Matches[2] -eq $AssetName) {
                $Expected = $Matches[1].ToLowerInvariant()
                break
            }
        }
    }
    if ([string]::IsNullOrWhiteSpace($Expected)) {
        throw "Checksum for $AssetName not found in $SumsPath"
    }
    $Actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $FilePath).Hash.ToLowerInvariant()
    if ($Actual -ne $Expected) {
        throw "SHA-256 mismatch for $AssetName (expected $Expected, got $Actual)"
    }
    Write-Host "Verified SHA-256 checksum ($AssetName)"
}

function Resolve-LatestTag([string]$RepoName) {
    $Url = "https://github.com/$RepoName/releases/latest"
    $Req = [System.Net.HttpWebRequest]::Create($Url)
    $Req.Method = "HEAD"
    $Req.AllowAutoRedirect = $true
    $Req.UserAgent = "hoofy-reader-installer"
    $Resp = $Req.GetResponse()
    try {
        $FinalUri = $Resp.ResponseUri.AbsoluteUri
    } finally {
        $Resp.Close()
    }
    $Tag = ($FinalUri.TrimEnd("/") -split "/")[-1]
    if ([string]::IsNullOrWhiteSpace($Tag) -or $Tag -eq "releases" -or $Tag -eq "latest") {
        throw "No published releases found yet at https://github.com/$RepoName/releases"
    }
    return $Tag
}

# --- Uninstall mode ---
if ($Uninstall) {
    if (Test-Path -LiteralPath $InstallDir) {
        Remove-Item -Recurse -Force -LiteralPath $InstallDir
        Write-Host "Removed $InstallDir"
    }
    if (-not $NoShortcut -and (Test-Path -LiteralPath $StartMenuShortcut)) {
        Remove-Item -Force -LiteralPath $StartMenuShortcut
        Write-Host "Removed Start Menu shortcut"
    }
    if (-not $NoPath) {
        Remove-FromUserPath $InstallDir
    }
    if (-not $NoRegistry) {
        if (Test-Path -LiteralPath $ProtocolRegPath) {
            Remove-Item -Recurse -Force -LiteralPath $ProtocolRegPath -ErrorAction SilentlyContinue
        }
        if (Test-Path -LiteralPath $UninstallRegPath) {
            Remove-Item -Recurse -Force -LiteralPath $UninstallRegPath -ErrorAction SilentlyContinue
        }
    }
    Write-Host "Hoofy Reader uninstalled. Your library and notes remain untouched in %APPDATA%\hoofy-reader."
    return
}

$ProcArch = if ($env:PROCESSOR_ARCHITECTURE) { $env:PROCESSOR_ARCHITECTURE.ToUpperInvariant() } else { "AMD64" }
$Arch = switch ($ProcArch) {
    "ARM64" { "arm64" }
    default { "x86_64" }
}
if ($Arch -eq "arm64") {
    Write-Warning "Windows ARM64 detected - falling back to x86_64 build (runs via Windows 11 Prism emulation)."
    $Arch = "x86_64"
}

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hoofy-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
    $ResolvedVersion = $Version.TrimStart("v")
    if (-not [string]::IsNullOrWhiteSpace($LocalArchive)) {
        if (-not (Test-Path -LiteralPath $LocalArchive)) {
            throw "Local archive not found: $LocalArchive"
        }
        $ArchiveFile = (Resolve-Path -LiteralPath $LocalArchive).Path
        $AssetName = Split-Path -Leaf $ArchiveFile
        if (-not [string]::IsNullOrWhiteSpace($LocalChecksums)) {
            Verify-Checksum $ArchiveFile $LocalChecksums $AssetName
        }
    } else {
        $Tag = if ($Version -eq "latest") { Resolve-LatestTag $Repo } elseif ($Version.StartsWith("v")) { $Version } else { "v$Version" }
        $ResolvedVersion = $Tag.TrimStart("v")
        $AssetName = "hoofy-reader-$ResolvedVersion-windows-$Arch.zip"
        $BaseUrl = "https://github.com/$Repo/releases/download/$Tag"
        $ArchiveFile = Join-Path $Tmp $AssetName
        $SumsFile = Join-Path $Tmp "SHA256SUMS.txt"

        Write-Host "Downloading Hoofy Reader $Tag (windows/$Arch)..."
        Invoke-WebRequest -Uri "$BaseUrl/$AssetName" -OutFile $ArchiveFile -UseBasicParsing

        try {
            Invoke-WebRequest -Uri "$BaseUrl/SHA256SUMS.txt" -OutFile $SumsFile -UseBasicParsing
            Verify-Checksum $ArchiveFile $SumsFile $AssetName
        } catch {
            Write-Warning "SHA256SUMS.txt could not be verified: $($_.Exception.Message)"
        }
    }

    $ExtractDir = Join-Path $Tmp "extract"
    Expand-Archive -LiteralPath $ArchiveFile -DestinationPath $ExtractDir -Force

    $ExeFound = Get-ChildItem -Path $ExtractDir -Recurse -Filter "hoofy-reader.exe" | Select-Object -First 1
    if (-not $ExeFound) {
        throw "Archive did not contain hoofy-reader.exe"
    }
    $SrcDir = $ExeFound.Directory.FullName

    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Copy-Item -Path (Join-Path $SrcDir "*") -Destination $InstallDir -Recurse -Force

    $ExePath = Join-Path $InstallDir "hoofy-reader.exe"
    $IconPath = Join-Path $InstallDir "hoofy-reader.ico"

    if (-not $NoPath) {
        Add-ToUserPath $InstallDir
    }

    if (-not $NoShortcut) {
        try {
            $Wsh = New-Object -ComObject WScript.Shell
            $Shortcut = $Wsh.CreateShortcut($StartMenuShortcut)
            $Shortcut.TargetPath = $ExePath
            $Shortcut.WorkingDirectory = $InstallDir
            $Shortcut.Description = "Hoofy Reader - Native GPU PDF, EPUB, MOBI & Manga Studio"
            if (Test-Path -LiteralPath $IconPath) {
                $Shortcut.IconLocation = "$IconPath,0"
            }
            $Shortcut.Save()
        } catch {
            Write-Warning "Could not create Start Menu shortcut: $($_.Exception.Message)"
        }
    }

    if (-not $NoRegistry) {
        try {
            # Register hoofy:// URL protocol handler for Obsidian deep-links (HKCU, no admin needed)
            New-Item -Path $ProtocolRegPath -Force | Out-Null
            Set-ItemProperty -Path $ProtocolRegPath -Name "(Default)" -Value "URL:Hoofy Reader Protocol"
            Set-ItemProperty -Path $ProtocolRegPath -Name "URL Protocol" -Value ""
            $CmdKey = Join-Path $ProtocolRegPath "shell\open\command"
            New-Item -Path $CmdKey -Force | Out-Null
            Set-ItemProperty -Path $CmdKey -Name "(Default)" -Value "`"$ExePath`" `"%1`""

            # Register Apps & Features uninstall entry
            New-Item -Path $UninstallRegPath -Force | Out-Null
            Set-ItemProperty -Path $UninstallRegPath -Name "DisplayName" -Value "Hoofy Reader"
            Set-ItemProperty -Path $UninstallRegPath -Name "DisplayVersion" -Value $ResolvedVersion
            Set-ItemProperty -Path $UninstallRegPath -Name "Publisher" -Value "Hoofy Reader Contributors"
            Set-ItemProperty -Path $UninstallRegPath -Name "InstallLocation" -Value $InstallDir
            if (Test-Path -LiteralPath $IconPath) {
                Set-ItemProperty -Path $UninstallRegPath -Name "DisplayIcon" -Value $IconPath
            }
            Set-ItemProperty -Path $UninstallRegPath -Name "UninstallString" -Value "powershell.exe -NoProfile -ExecutionPolicy Bypass -Command `"`$env:HOOFY_UNINSTALL='1'; irm https://raw.githubusercontent.com/$Repo/master/install.ps1 | iex`""
            Set-ItemProperty -Path $UninstallRegPath -Name "NoModify" -Value 1 -Type DWord
            Set-ItemProperty -Path $UninstallRegPath -Name "NoRepair" -Value 1 -Type DWord
        } catch {
            Write-Warning "Could not register Windows shell/protocol entries: $($_.Exception.Message)"
        }
    }

    Write-Host ""
    Write-Host "Hoofy Reader installed successfully!"
    Write-Host "  Executable : $ExePath"
    if (-not $NoShortcut) {
        Write-Host "  Start Menu : $StartMenuShortcut"
    }
    Write-Host ""
    Write-Host "Open 'Hoofy Reader' from the Start Menu or run: hoofy-reader"
} finally {
    if (Test-Path -LiteralPath $Tmp) {
        Remove-Item -Recurse -Force -LiteralPath $Tmp -ErrorAction SilentlyContinue
    }
}
