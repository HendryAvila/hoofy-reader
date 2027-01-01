#Requires -Version 5.1
<#
.SYNOPSIS
Stages Blood 0.0.22's pkg/ui and its 7 subpackages into vendor/ui* on Windows
and applies Hoofy Reader's Scene.scroll_id_by extension idempotently.
#>
[CmdletBinding()]
param(
    [string]$BloodTag = $(if ($env:HOOFY_BLOOD_TAG) { $env:HOOFY_BLOOD_TAG } else { "v0.0.22" })
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$UiDir = Join-Path $Root "vendor\ui"
$StepFile = Join-Path $UiDir "step.blood"

if ((Test-Path (Join-Path $UiDir "ui.blood")) -and
    (Test-Path (Join-Path $Root "vendor\ui_app\runner.blood")) -and
    (Test-Path $StepFile) -and
    ((Get-Content -LiteralPath $StepFile -Raw) -match "Scene\.scroll_id_by")) {
    Write-Host "vendor/ui* already staged at $(Join-Path $Root 'vendor')"
    exit 0
}

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hoofy-ui-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
    $Archive = Join-Path $Tmp "blood-$BloodTag.tar.gz"
    $Url = "https://github.com/anomalyco/blood/archive/refs/tags/$BloodTag.tar.gz"
    Write-Host "Fetching Blood UI snapshot ($BloodTag) from $Url ..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $Url -OutFile $Archive -UseBasicParsing

    $SrcTop = Join-Path $Tmp "src"
    New-Item -ItemType Directory -Force -Path $SrcTop | Out-Null
    $TagNoV = $BloodTag.TrimStart("v")
    $SysTar = Join-Path $env:SystemRoot "System32\tar.exe"
    if (-not (Test-Path $SysTar)) { $SysTar = "tar.exe" }
    & $SysTar -xzf $Archive -C $SrcTop --strip-components=1 "blood-$TagNoV/pkg/ui"
    if ($LASTEXITCODE -ne 0) {
        throw "tar.exe failed to extract pkg/ui from $Archive"
    }

    $SrcUi = Join-Path $SrcTop "pkg\ui"
    if (-not (Test-Path (Join-Path $SrcUi "ui.blood"))) {
        throw "Expected pkg/ui/ui.blood inside $Url"
    }

    New-Item -ItemType Directory -Force -Path (Join-Path $Root "vendor") | Out-Null

    $SubPkgs = @("app", "authority", "doc", "handoff", "inbox", "render_plan", "tokens")
    foreach ($sub in $SubPkgs) {
        $Dst = Join-Path $Root "vendor\ui_$sub"
        if (Test-Path $Dst) { Remove-Item -Recurse -Force $Dst }
        Copy-Item -Recurse -Force (Join-Path $SrcUi $sub) $Dst
        Get-ChildItem -Path $Dst -Recurse -Filter "*_tests.blood" -ErrorAction SilentlyContinue | Remove-Item -Force
    }

    if (Test-Path $UiDir) { Remove-Item -Recurse -Force $UiDir }
    Copy-Item -Recurse -Force $SrcUi $UiDir
    foreach ($rmDir in @("app", "authority", "doc", "handoff", "inbox", "render_plan", "tokens", "android", "desktop", "examples", "terminal", "web")) {
        $p = Join-Path $UiDir $rmDir
        if (Test-Path $p) { Remove-Item -Recurse -Force $p }
    }
    Get-ChildItem -Path $UiDir -Filter "*_tests.blood" -ErrorAction SilentlyContinue | Remove-Item -Force

    $Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

    $UiAppManifest = @"
/// Desktop pull-yield application runner (``ui.app``) staged from Blood 0.0.22.
Package {
    name: "ui.app"
    caps: []
    deps: [
        Dep { name: "ui", allow_ffi: true },
        Dep { name: "ui.tokens" },
    ]
    batches: [
        Batch { name: "ui.app", include: ["vendor/ui_app/*.blood"] }
    ]
}
"@ -replace "`r`n", "`n"
    [System.IO.File]::WriteAllText((Join-Path $Root "vendor\ui_app\package.blood"), $UiAppManifest + "`n", $Utf8NoBom)

    foreach ($sub in @("authority", "doc", "handoff", "inbox", "render_plan", "tokens")) {
        $Manifest = @"
Package {
    name: "ui.$sub"
    caps: []
    batches: [ Batch { name: "ui.$sub", include: ["vendor/ui_$sub/*.blood"] } ]
}
"@ -replace "`r`n", "`n"
        [System.IO.File]::WriteAllText((Join-Path $Root "vendor\ui_$sub\package.blood"), $Manifest + "`n", $Utf8NoBom)
    }

    $PkgPath = Join-Path $UiDir "package.blood"
    $PkgText = ([System.IO.File]::ReadAllText($PkgPath, $Utf8NoBom)) -replace "`r`n", "`n"
    $PkgText = $PkgText.Replace('Dep { name: "abi" },', 'Dep { name: "abi", source: .Blood },')
    $PkgText = $PkgText.Replace("    test_deps: [Dep { name: `"verify`" }]`n", "")
    $PkgText = $PkgText.Replace(
        "        Batch { name: `"ui`", include: [`"pkg/ui/*.blood`"], exclude: [`"pkg/ui/*_tests.blood`"] }`n        Batch { name: `"tests`", marks: [.Test, .Leaf], include: [`"pkg/ui/*_tests.blood`"] }",
        "        Batch { name: `"ui`", include: [`"vendor/ui/*.blood`"] }"
    )
    [System.IO.File]::WriteAllText($PkgPath, $PkgText, $Utf8NoBom)

    $StepText = ([System.IO.File]::ReadAllText($StepFile, $Utf8NoBom)) -replace "`r`n", "`n"
    if ($StepText -notmatch "Scene\.scroll_id_by") {
        $Needle = "pub fn Scene.scroll_of<Msg>(w: ui.Scene<Msg>, id: ui.Id) -> f32 {`n    w.eph.scroll_of(id)`n}`n"
        if (-not $StepText.Contains($Needle)) {
            throw "Could not locate Scene.scroll_of anchor in vendor/ui/step.blood"
        }
        $Patch = $Needle + @"

/// Programmatically advance the scroll container ``id`` by ``dy`` logical points (positive scrolls
/// down), clamped to its scrollable range. Returns true when the offset moved.
@budget(max_heap_allocs: 0)
pub fn Scene.scroll_id_by<Msg>(mut w: Scene<Msg>, id: ui.Id, dy: f32) -> bool {
    if !std.f32.is_finite(dy) || dy == 0.0 { return false }
    let .Some(s) = w.scroll_range_for(id.bits) else { return false }
    if s.most <= 0.0 { return false }
    let moved = w.eph.scroll_by(id, dy, s.most, w.now_ns)
    if moved { w.scroll_moved = true }
    moved
}
"@ -replace "`r`n", "`n"
        $StepText = $StepText.Replace($Needle, $Patch + "`n")
        [System.IO.File]::WriteAllText($StepFile, $StepText, $Utf8NoBom)
    }

    Write-Host "Staged vendor/ui* from Blood $BloodTag cleanly."
} finally {
    if (Test-Path $Tmp) { Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue }
}
