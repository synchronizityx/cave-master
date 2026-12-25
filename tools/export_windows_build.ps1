# Export standalone Windows Cave Master builds with the .pck embedded in each .exe.
# Output per version folder:
#   CaveMaster_vX.Y.Z_PC.exe
#   CaveMaster_vX.Y.Z_MobileTester.exe
# Also refreshes LATEST copies in C:\Users\jonat\Cave Master Builds\

param(
	[string]$ProjectPath = "",
	[string]$GodotPath = "C:\Users\jonat\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.8-stable_win64_console.exe",
	[string]$BuildsRoot = "C:\Users\jonat\Cave Master Builds",
	[switch]$SkipLatest
)

$ErrorActionPreference = "Stop"

function Write-Utf8NoBom([string]$Path, [string]$Text) {
	$utf8 = New-Object System.Text.UTF8Encoding $false
	[System.IO.File]::WriteAllText($Path, $Text, $utf8)
}

function Test-Utf8Bom([string]$Path) {
	if (-not (Test-Path $Path)) {
		return $false
	}
	$bytes = [System.IO.File]::ReadAllBytes($Path)
	return $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
}

if ($ProjectPath -eq "") {
	$ProjectPath = Split-Path -Parent $PSScriptRoot
}
$ProjectPath = (Resolve-Path $ProjectPath).Path

if (-not (Test-Path $GodotPath)) {
	throw "Godot not found: $GodotPath"
}

$gameGd = Join-Path $ProjectPath "scripts\cave_master\game.gd"
if (-not (Test-Path $gameGd)) {
	throw "Missing $gameGd"
}

$versionLine = Select-String -Path $gameGd -Pattern 'version_label\.text\s*=\s*"([^"]+)"' | Select-Object -First 1
if (-not $versionLine) {
	throw "Could not read version_label.text from game.gd"
}

$label = $versionLine.Matches[0].Groups[1].Value
if ($label -notmatch 'v(\d+\.\d+(?:\.\d+)?)') {
	throw "Could not parse version from: $label"
}
$version = $Matches[1]
if ($version -eq "0.5") {
	$version = "0.5.0"
}

$edition = ""
if ($label -match '—\s*(.+)$') {
	$edition = $Matches[1].Trim()
} elseif ($label -match '-\s*(.+Edition)\s*$') {
	$edition = $Matches[1].Trim()
}

$folderName = "v$version"
if ($edition -ne "") {
	$slug = ($edition -replace '\s+Edition$', '' -replace '[^A-Za-z0-9]+', '_').Trim('_')
	if ($slug -ne "") {
		$folderName = "v${version}_$slug"
	}
}

$outDir = Join-Path $BuildsRoot $folderName
$pcExe = Join-Path $outDir "CaveMaster_v${version}_PC.exe"
$mobileExe = Join-Path $outDir "CaveMaster_v${version}_MobileTester.exe"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function Ensure-ExportPresets([string]$Root) {
	$presets = Join-Path $Root "export_presets.cfg"
	$needsWrite = -not (Test-Path $presets)
	if (-not $needsWrite) {
		$text = Get-Content -Path $presets -Raw
		if ($text -notmatch 'name="Windows Desktop"' -or $text -notmatch 'name="Windows Mobile Tester"' -or (Test-Utf8Bom $presets)) {
			$needsWrite = $true
		}
	}
	if (-not $needsWrite) {
		return
	}
	$repoPresets = Join-Path (Split-Path -Parent $PSScriptRoot) "export_presets.cfg"
	if ((Test-Path $repoPresets) -and ((Resolve-Path $repoPresets).Path -ne $presets)) {
		Copy-Item -Path $repoPresets -Destination $presets -Force
		if (-not (Test-Utf8Bom $presets)) {
			return
		}
	}
	$fallbackPresets = @"
[preset.0]

name="Windows Desktop"
platform="Windows Desktop"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/CaveMaster.exe"
encryption_include_filters=""
encryption_exclude_filters=""
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
binary_format/embed_pck=true
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false

[preset.1]

name="Windows Mobile Tester"
platform="Windows Desktop"
runnable=true
dedicated_server=false
custom_features="mobile_tester"
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/CaveMaster_MobileTester.exe"
encryption_include_filters=""
encryption_exclude_filters=""
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.1.options]

custom_template/debug=""
custom_template/release=""
binary_format/embed_pck=true
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
"@
	Write-Utf8NoBom $presets $fallbackPresets
}

function Enable-LegacyMobileTester([string]$Root) {
	$game = Join-Path $Root "scripts\cave_master\game.gd"
	$text = Get-Content -Path $game -Raw
	if ($text -match 'mobile_tester') {
		return
	}
	Get-ChildItem -Path (Join-Path $Root "scripts") -Recurse -Filter "*.gd" | Where-Object { $_.Name -ne "audio_hub.gd" } | ForEach-Object {
		$src = Get-Content -Path $_.FullName -Raw
		$next = $src.Replace('OS.has_feature("web")', '(OS.has_feature("web") or OS.has_feature("mobile_tester"))')
		if ($next -ne $src) {
			Write-Utf8NoBom $_.FullName $next
		}
	}
	$gameText = Get-Content -Path $game -Raw
	$inject = @"
func _fit_display() -> void:
	if OS.has_feature("mobile_tester") and DisplayServer.get_name() != "headless":
		var tester_window := get_window()
		tester_window.size = Vector2i(430, 765)
		var tester_screen := DisplayServer.screen_get_size()
		tester_window.position = Vector2i((tester_screen.x - 430) / 2, (tester_screen.y - 765) / 2)
		tester_window.title = "Cave Master Mobile Tester"

"@
	if ($gameText -notmatch 'Cave Master Mobile Tester') {
		$gameText = $gameText.Replace("func _fit_display() -> void:", $inject.TrimEnd() + "`r`n")
	}
	$toggle = "RunState.portrait = not RunState.portrait"
	$togglePatch = @"
RunState.portrait = not RunState.portrait
	if OS.has_feature("mobile_tester") and DisplayServer.get_name() != "headless":
		var tester_window := get_window()
		var tester_size := Vector2i(430, 765) if RunState.portrait else Vector2i(765, 430)
		tester_window.size = tester_size
		var tester_screen := DisplayServer.screen_get_size()
		tester_window.position = Vector2i((tester_screen.x - tester_size.x) / 2, (tester_screen.y - tester_size.y) / 2)
"@
	if ($gameText.Contains($toggle) -and $gameText -notmatch 'tester_size') {
		$gameText = $gameText.Replace($toggle, $togglePatch.TrimEnd())
	}
	if ($gameText -match 'layout_button\.visible = false') {
		$gameText = $gameText.Replace('layout_button.visible = false', 'layout_button.visible = _html_play()')
	}
	Write-Utf8NoBom $game $gameText
}

function Export-One([string]$Preset, [string]$OutExe) {
	Write-Host "Exporting $Preset -> $OutExe"
	& $GodotPath --headless --path $ProjectPath --export-release $Preset $OutExe
	if ($LASTEXITCODE -ne 0) {
		throw "Godot export failed for $Preset with exit code $LASTEXITCODE"
	}
	if (-not (Test-Path $OutExe)) {
		throw "Export finished but $OutExe is missing"
	}
	$exe = Get-Item $OutExe
	if ($exe.Length -lt 1MB) {
		throw "Exported exe looks too small: $($exe.Length) bytes"
	}
	Write-Host ("OK {0} ({1:N1} MB)" -f $OutExe, ($exe.Length / 1MB))
}

$template = Join-Path $env:APPDATA "Godot\export_templates\4.8.stable\windows_release_x86_64.exe"
if (-not (Test-Path $template)) {
	throw "Windows export template missing: $template"
}

Ensure-ExportPresets $ProjectPath
$portraitShell = Join-Path $ProjectPath "scripts\cave_master\portrait_shell.gd"
$exportMobile = Test-Path $portraitShell

Write-Host "Exporting $label"
Write-Host "Project: $ProjectPath"

Export-One "Windows Desktop" $pcExe

if ($exportMobile) {
	Enable-LegacyMobileTester $ProjectPath
	Export-One "Windows Mobile Tester" $mobileExe
} else {
	Write-Host "Skipping Mobile Tester: this version has no Portrait shell."
}

if (-not $SkipLatest) {
	Copy-Item -Path $pcExe -Destination (Join-Path $BuildsRoot "CaveMaster_LATEST_PC.exe") -Force
	Copy-Item -Path $pcExe -Destination (Join-Path $BuildsRoot "CaveMaster_LATEST.exe") -Force
	$latestNote = "$label`r`nPC: $pcExe"
	if ($exportMobile) {
		Copy-Item -Path $mobileExe -Destination (Join-Path $BuildsRoot "CaveMaster_LATEST_MobileTester.exe") -Force
		$latestNote += "`r`nMobile Tester: $mobileExe"
	}
	Write-Utf8NoBom (Join-Path $BuildsRoot "LATEST.txt") $latestNote
	Write-Host "LATEST refreshed in $BuildsRoot"
}
