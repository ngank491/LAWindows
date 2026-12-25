# Kiem thu that: LAWindows.exe /S roi go im lang. CHI chay tren may ao / GitHub Actions (can Administrator),
# vi se cai va go LAWindows that o C:\Program Files. Can -Force de tranh chay nham.
param([string]$Exe = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist\LAWindows.exe'), [switch]$Force)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:ProgramFiles 'LAWindows'
$key = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\LAWindows'
$lnk = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'LAWindows.lnk'
if (-not $Force) { throw 'Them -Force neu day la may ao dung de thu.' }
if (Test-Path -LiteralPath $dir) { throw "$dir da co san - khong thu tren may nay." }
$ver = [IO.File]::ReadAllText((Join-Path (Split-Path -Parent $PSScriptRoot) 'version.txt')).Trim()

foreach ($round in 1, 2) {   # lan 2: cai de khi da co san
    $p = Start-Process $Exe -ArgumentList '/S' -PassThru; $null = $p.Handle
    if (-not $p.WaitForExit(180000)) { throw 'Cai qua 3 phut' }
    if ($p.ExitCode -ne 0) { throw "Cai: ma thoat $($p.ExitCode)" }
}
$e = Get-ItemProperty -LiteralPath $key
if ($e.DisplayVersion -ne $ver) { throw "DisplayVersion $($e.DisplayVersion), can $ver" }
foreach ($f in 'LAWindows.exe', 'LAWindows.ps1', 'LAWindows-Setup.ps1', 'lib\Install.ps1') { if (-not (Test-Path -LiteralPath (Join-Path $dir $f))) { throw "Thieu $f" } }
if (-not (Test-Path -LiteralPath $lnk)) { throw 'Thieu loi tat Start Menu' }
if (@(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { [string]$_.CommandLine -like '*\LAWindows.ps1*' }).Count) { throw 'Cai im lang ma van mo giao dien' }
Write-Host "[PASS] Cai im lang $ver"

if ($e.QuietUninstallString -notmatch '^"([^"]+)"\s+(.+)$') { throw 'QuietUninstallString sai' }
$p = Start-Process $Matches[1] -ArgumentList $Matches[2] -PassThru; $null = $p.Handle
if (-not $p.WaitForExit(120000)) { throw 'Go qua 2 phut' }
if ($p.ExitCode -ne 0) { throw "Go: ma thoat $($p.ExitCode)" }
foreach ($x in $dir, $key, $lnk) { if (Test-Path -LiteralPath $x) { throw "Con sot $x" } }
Write-Host '[PASS] Go im lang'
