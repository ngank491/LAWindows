# Tao manifest winget cho mot ban da phat hanh tren GitHub (tu ban 3.1.0: ban cu chua co cai im lang /S).
#   powershell -ExecutionPolicy Bypass -File tools\New-WingetManifest.ps1 [-Version 3.1.0]
# Tai LAWindows.exe cua ban do de tinh SHA-256, ghi 4 file vao dist\winget\<version> roi chay "winget validate".
# -Exe <file>: dung file co san thay vi tai ve (de thu).
param([string]$Version, [string]$Id = 'LinhAnhDigital.LAWindows', [string]$Exe)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Version) { $Version = [IO.File]::ReadAllText((Join-Path $root 'version.txt')).Trim() }
if ([version]$Version -lt [version]'3.1.0') { throw 'Ban nay chua co cai im lang (/S), winget khong nhan. Can 3.1.0 tro len.' }
$repo = 'https://github.com/ngank491/LAWindows'
$url = "$repo/releases/download/v$Version/LAWindows.exe"
$tmp = $null
if (-not $Exe) {
    $tmp = Join-Path $env:TEMP ('LAWindows-winget-' + [guid]::NewGuid().ToString('N') + '.exe')
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    (New-Object Net.WebClient).DownloadFile($url, $tmp); $Exe = $tmp
}
$sha = (Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash
if ($tmp) { Remove-Item -LiteralPath $tmp -Force }
$out = Join-Path $root "dist\winget\$Version"
New-Item -ItemType Directory -Path $out -Force | Out-Null
$mv = '1.28.0'
function Write-Manifest([string]$Name, [string]$Type, [string]$Body) {
    $t = "# yaml-language-server: `$schema=https://aka.ms/winget-manifest.$Type.$mv.schema.json`n`nPackageIdentifier: $Id`nPackageVersion: $Version`n$($Body.Trim() -replace "`r", '')`nManifestType: $Type`nManifestVersion: $mv`n"
    [IO.File]::WriteAllText((Join-Path $out $Name), $t, (New-Object Text.UTF8Encoding $false))
}
Write-Manifest "$Id.yaml" 'version' 'DefaultLocale: en-US'
Write-Manifest "$Id.installer.yaml" 'installer' @"
Platform:
- Windows.Desktop
MinimumOSVersion: 10.0.17763.0
InstallerType: exe
Scope: machine
InstallModes:
- silent
InstallerSwitches:
  Silent: /S
  SilentWithProgress: /S
UpgradeBehavior: install
ElevationRequirement: elevatesSelf
ProductCode: LAWindows
Installers:
- Architecture: x64
  InstallerUrl: $url
  InstallerSha256: $sha
"@
$common = @"
Publisher: Linh Anh Digital
PublisherUrl: https://linhanhdigital.com
PublisherSupportUrl: $repo/issues
PrivacyUrl: $repo/blob/main/PRIVACY.md
PackageName: LAWindows
PackageUrl: $repo
License: MIT
LicenseUrl: $repo/blob/main/LICENSE
Copyright: (c) 2026 Linh Anh Digital
"@
Write-Manifest "$Id.locale.en-US.yaml" 'defaultLocale' @"
PackageLocale: en-US
$common
ShortDescription: Clean up, uninstall apps completely, fix and maintain Windows 10/11.
Description: LAWindows removes junk files, uninstalls apps with their leftovers, manages startup items and Windows settings, updates software and drivers, and fixes common network and printer problems. Available in Vietnamese and English.
Tags:
- cleaner
- maintenance
- uninstaller
- windows
ReleaseNotesUrl: $repo/releases/tag/v$Version
"@
Write-Manifest "$Id.locale.vi-VN.yaml" 'locale' @"
PackageLocale: vi-VN
$common
ShortDescription: Dọn dẹp, gỡ ứng dụng sạch, sửa lỗi và bảo trì Windows 10/11.
"@
Write-Host "Da tao $out"
if (Get-Command winget -ErrorAction SilentlyContinue) { winget validate --manifest $out --disable-interactivity; if ($LASTEXITCODE -ne 0) { throw "winget validate: ma $LASTEXITCODE" } }
