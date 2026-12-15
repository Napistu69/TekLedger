<#
  Build TekLedger.exe natively on Windows with PyInstaller, then the installer, portable zip and SHA256SUMS.txt.
  The installer needs Inno Setup 6 (free, open source); -SkipInstaller makes only the zip.

  Usage (from the folder holding this script):
    powershell -ExecutionPolicy Bypass -File .\build_windows.ps1
    powershell -ExecutionPolicy Bypass -File .\build_windows.ps1 -RunTests

  Safety:
    * Copies the source into -BuildRoot\src and builds there. Nothing is written back to the source folder.
    * Refuses to run if the source or build root is inside C:\TekTribe or a Proton Drive folder.
    * Needs internet only for "pip install" (PySide6, ReportLab, Pillow, PyInstaller, pytest). The finished .exe makes no network calls
      except the update check you trigger yourself.
#>
param(
  [string]$BuildRoot = (Join-Path $env:USERPROFILE "TekTribeTools\build-ledger"),
  [string]$Python = "py",
  [switch]$RunTests,
  [switch]$SkipInstaller
)
$ErrorActionPreference = "Stop"
$Src = $PSScriptRoot

function Assert-NotProtected([string]$Path, [string]$What) {
  $full = [System.IO.Path]::GetFullPath($Path).TrimEnd('\')
  if ($full -like "C:\TekTribe" -or $full -like "C:\TekTribe\*" -or $full -match "(?i)proton ?drive") {
    throw "$What is inside C:\TekTribe or Proton Drive ($full). Move it to e.g. $env:USERPROFILE\TekTribeTools and rerun."
  }
}
Assert-NotProtected $Src "Source folder"
Assert-NotProtected $BuildRoot "Build root"

Write-Host "== TekLedger build ==" -ForegroundColor Yellow
Write-Host "Source:     $Src"
Write-Host "Build root: $BuildRoot"

$Work = Join-Path $BuildRoot "src"
$Venv = Join-Path $BuildRoot "venv"
$Dist = Join-Path $BuildRoot "dist"
New-Item -ItemType Directory -Force -Path $BuildRoot | Out-Null
if (Test-Path $Work) { Remove-Item -Recurse -Force $Work }   # only our own copy under BuildRoot
New-Item -ItemType Directory -Force -Path $Work | Out-Null
foreach ($item in @("app.py", "tekledger", "assets", "docs", "tests", "tools", "tekledger.spec", "packaging",
                    "requirements.txt", "requirements-build.txt",
                    "LICENSE", "NOTICE", "CHANGELOG.md", "README.md", "build_windows.ps1", ".github")) {
  Copy-Item -Recurse -Force (Join-Path $Src $item) $Work
}

if (-not (Test-Path (Join-Path $Venv "Scripts\python.exe"))) {
  if ($Python -eq "py") { & py -3 -m venv $Venv } else { & $Python -m venv $Venv }
  if ($LASTEXITCODE -ne 0) { throw "Could not create a venv. Install Python 3.12+ from python.org." }
}
$Py = Join-Path $Venv "Scripts\python.exe"
& $Py -m pip install --upgrade pip | Out-Null
& $Py -m pip install -r (Join-Path $Work "requirements-build.txt")
if ($LASTEXITCODE -ne 0) { throw "pip install failed" }

if ($RunTests) {
  Push-Location $Work
  & $Py -m pytest tests -q
  $code = $LASTEXITCODE
  Pop-Location
  if ($code -ne 0) { throw "Tests failed" }
}

Push-Location $Work
& $Py -m PyInstaller --noconfirm --clean --distpath $Dist --workpath (Join-Path $BuildRoot "work") tekledger.spec
$code = $LASTEXITCODE
Pop-Location
if ($code -ne 0) { throw "PyInstaller failed" }

$AppDir = Join-Path $Dist "TekLedger"
# LICENSE and NOTICE go right next to TekLedger.exe (the README promises it), not only inside _internal
Copy-Item -Force (Join-Path $Work "LICENSE") $AppDir
Copy-Item -Force (Join-Path $Work "NOTICE") $AppDir
# Belt and braces: the spec already drops these three Qt files (not needed, and Qt6Network.dll is network code).
foreach ($dll in @("opengl32sw.dll", "qtuiotouchplugin.dll", "Qt6Network.dll")) {
  Get-ChildItem -Path $AppDir -Recurse -Filter $dll -ErrorAction SilentlyContinue | Remove-Item -Force
}

$Exe = Join-Path $AppDir "TekLedger.exe"
$Diag = Join-Path $Dist "diagnose.json"          # outside the app folder, so it never ends up in the zip
if (Test-Path $Diag) { Remove-Item -Force $Diag }
Start-Process -FilePath $Exe -ArgumentList @("--diagnose", "`"$Diag`"") -Wait   # windowed exe: wait for it
if (-not (Test-Path $Diag)) { throw "TekLedger.exe --diagnose wrote nothing" }

# The release set: Windows Installer, portable zip (the whole TekLedger folder) and SHA256SUMS.txt, in <BuildRoot>\release.
$Version = (& $Py -c "import sys; sys.path.insert(0, r'$Work'); from tekledger import APP_VERSION; print(APP_VERSION)").Trim()
$Release = Join-Path $BuildRoot "release"
& (Join-Path $Work "packaging\make_release.ps1") -AppDir $AppDir -Version $Version -OutDir $Release -SkipInstaller:$SkipInstaller

$hash = (Get-FileHash -Algorithm SHA256 $Exe).Hash
$size = "{0:N1} MB" -f ((Get-Item $Exe).Length / 1MB)
Write-Host ""
Write-Host "Built: $Exe ($size)" -ForegroundColor Cyan
Write-Host "SHA-256: $hash"
Write-Host "Release files: $Release" -ForegroundColor Cyan
Get-Content $Diag
