# Build a standalone Windows version of the app with PyInstaller (folder build).
#
# Result: dist\windows\RVERemoteTiming\RVERemoteTiming.exe plus its _internal
# folder, and the same folder zipped as
# dist\windows\RVERemoteTiming-<version>-windows.zip.
# Copy the zip (or the whole folder) to the target machine; Python is not
# needed there. The exe looks for config.json in its own folder.
#
# PyInstaller is pinned here and only used for the build; it is not a
# dependency of the project.

$ErrorActionPreference = "Stop"
$PyInstallerVersion = "6.22.3"
$Name = "RVERemoteTiming"

Set-Location $PSScriptRoot

# Entry point of the exe. rve_timing\__main__.py uses relative imports and
# main.py changes to its own folder, which is _internal in the build; so a
# small launcher starts in the folder of the exe instead.
# Separate folders from the Linux build (build_linux.sh), so the two never mix.
$work = Join-Path $PSScriptRoot "build\windows"
$dist = Join-Path $PSScriptRoot "dist\windows"
New-Item -ItemType Directory -Force -Path $work | Out-Null
$launcher = Join-Path $work "launcher.py"
@'
import os
import sys

# Look up config.json next to the exe, wherever it is started from.
os.chdir(os.path.dirname(sys.executable))

from rve_timing.__main__ import main

sys.exit(main())
'@ | Set-Content -Path $launcher -Encoding utf8

# As a module: starting the pyinstaller.exe shim from the uv cache can be
# blocked by security policies ("access denied").
uv run --with "pyinstaller==$PyInstallerVersion" python -m PyInstaller `
    --noconfirm `
    --clean `
    --windowed `
    --name $Name `
    --paths $PSScriptRoot `
    --collect-data tzdata `
    --workpath (Join-Path $work "pyinstaller") `
    --specpath $work `
    --distpath $dist `
    $launcher
if ($LASTEXITCODE -ne 0) {
    throw "PyInstaller failed with exit code $LASTEXITCODE."
}

# Ship the example config next to the exe as a starting point.
Copy-Item (Join-Path $PSScriptRoot "config.example.json") (Join-Path $dist $Name) -Force

# Zip the folder for shipping, with the app version in the file name. The
# version is read from rve_timing\version.py (APP_VERSION).
$versionFile = Join-Path $PSScriptRoot "rve_timing\version.py"
$match = Select-String -Path $versionFile -Pattern '^APP_VERSION\s*=\s*"([^"]+)"'
if (-not $match) {
    throw "APP_VERSION not found in $versionFile."
}
$version = $match.Matches[0].Groups[1].Value
$zip = Join-Path $dist "$Name-$version-windows.zip"
# The zip contains the folder RVERemoteTiming with the exe inside.
Compress-Archive -Path (Join-Path $dist $Name) -DestinationPath $zip -Force

Write-Host "Built dist\windows\$Name\$Name.exe"
Write-Host "Zipped to dist\windows\$Name-$version-windows.zip"
