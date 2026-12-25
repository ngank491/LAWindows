# LAWindows - Dong goi ban phat hanh.
#   powershell -ExecutionPolicy Bypass -File .\build.ps1
# Ket qua trong dist\:
#   LAWindows.exe        - mot file duy nhat, nhap dup la chay (tu cai vao C:\Program Files\LAWindows)
#   LAWindows.zip        - ban thu muc (chay Start-LAWindows.cmd); cung la goi ma tinh nang tu cap nhat tai ve
#   SHA256SUMS.txt     - ma kiem tra cua hai file tren
#   release-notes.md   - ghi chu phien ban lay tu CHANGELOG.md
# Chi dung cong cu co san trong Windows (.NET Framework 4.x: csc.exe), khong can cai them gi.
# Ky so (release.yml goi khi da co SignPath): -CoreOnly dung rieng DLL de ky truoc; -SignedCore <thu muc> dong goi voi DLL da ky;
# -SumsOnly tinh lai SHA256SUMS.txt sau khi LAWindows.exe trong dist da ky.
param([switch]$CheckOnly, [switch]$CoreOnly, [string]$SignedCore, [switch]$SumsOnly)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$version = ([IO.File]::ReadAllText((Join-Path $root 'version.txt'))).Trim()
[void][version]$version
Write-Host "LAWindows $version"

function Write-Sums {
    $lines = foreach ($n in 'LAWindows.exe', 'LAWindows.zip') { '{0}  {1}' -f (Get-FileHash (Join-Path $root "dist\$n") -Algorithm SHA256).Hash.ToLowerInvariant(), $n }
    [IO.File]::WriteAllLines((Join-Path $root 'dist\SHA256SUMS.txt'), $lines)
}
if ($SumsOnly) { Write-Sums; return }

# 1. Kiem tra cu phap moi file PowerShell
$bad = 0
foreach ($f in Get-ChildItem $root -Recurse -Filter *.ps1 | Where-Object { $_.FullName -notlike "$root\dist\*" }) {
    $tok = $null; $err = $null
    [void][Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$tok, [ref]$err)
    foreach ($e in $err) { Write-Host "  $($f.Name):$($e.Extent.StartLineNumber) $($e.Message)" -ForegroundColor Red; $bad++ }
    $head = [IO.File]::ReadAllBytes($f.FullName)
    if ($head.Length -lt 3 -or $head[0] -ne 0xEF -or $head[1] -ne 0xBB) { Write-Host "  $($f.Name): thiếu UTF-8 BOM (chữ tiếng Việt sẽ lỗi trong PowerShell 5.1)" -ForegroundColor Red; $bad++ }
}
foreach ($j in Get-ChildItem (Join-Path $root 'data') -Filter *.json) { try { [void](Get-Content $j.FullName -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { Write-Host "  $($j.Name): JSON lỗi – $($_.Exception.Message)" -ForegroundColor Red; $bad++ } }
if ($bad) { throw "Có $bad lỗi, dừng đóng gói." }
Write-Host '  Cú pháp OK'
if ($CheckOnly) { return }

$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe' }
$fx = Split-Path $csc
function Invoke-Csc([string[]]$CscArgs) {
    $out = & $csc /nologo @CscArgs 2>&1
    if ($LASTEXITCODE -ne 0) { $out | ForEach-Object { Write-Host $_ -ForegroundColor Red }; throw 'Biên dịch lỗi.' }
}

$dist = Join-Path $root 'dist'
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
$stage = Join-Path $dist 'LAWindows'
New-Item -ItemType Directory -Path $stage -Force | Out-Null

# 2. Bien dich phan loi C# thanh DLL (ten kem ma bam cua Core.cs; luc chay LAWindows kiem tra ma nay)
$core = Join-Path $root 'lib\Core.cs'
$sha = [Security.Cryptography.SHA256]::Create()
$hash = ([BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($core))) -replace '-', '').Substring(0, 12)
New-Item -ItemType Directory -Path (Join-Path $stage 'bin') -Force | Out-Null
# Tham chieu WPF (bo chuyen doi dich chuoi trong giao dien)
$wpf = @(foreach ($n in 'PresentationFramework', 'PresentationCore', 'WindowsBase', 'System.Xaml') { '/reference:' + ([Reflection.Assembly]::LoadWithPartialName($n)).Location })
$verCs = Join-Path $dist 'BuildInfo.cs'
$v4 = ([version]$version)
$fileVer = '{0}.{1}.{2}.0' -f $v4.Major, $v4.Minor, [Math]::Max(0, $v4.Build)
$asm = @(
    "[assembly: System.Reflection.AssemblyVersion(`"$fileVer`")]", "[assembly: System.Reflection.AssemblyFileVersion(`"$fileVer`")]",
    "[assembly: System.Reflection.AssemblyInformationalVersion(`"$version`")]",
    '[assembly: System.Reflection.AssemblyTitle("LAWindows")]', '[assembly: System.Reflection.AssemblyProduct("LAWindows")]',
    '[assembly: System.Reflection.AssemblyDescription("LAWindows – Dọn dẹp, gỡ ứng dụng sạch và tối ưu Windows 10/11")]',
    '[assembly: System.Reflection.AssemblyCompany("Linh Anh Digital")]', '[assembly: System.Reflection.AssemblyCopyright("© 2026 Linh Anh Digital")]'
) -join "`n"
[IO.File]::WriteAllText($verCs, "$asm`nnamespace LAWindows { static class BuildInfo { public const string Version = `"$version`"; } }`n")
$coreDll = "$stage\bin\LAWindows.Core.$hash.dll"
if ($SignedCore) { Copy-Item -LiteralPath (Join-Path $SignedCore "LAWindows.Core.$hash.dll") $coreDll -ErrorAction Stop }
else { Invoke-Csc (@('/target:library', '/optimize+', '/codepage:65001', "/out:$coreDll") + $wpf + @($core, $verCs)) }
if ($CoreOnly) { Remove-Item $verCs; Write-Host "  Core: $coreDll"; return }
Write-Host "  Core: LAWindows.Core.$hash.dll"

# 3. Bieu tuong
$ico = Join-Path $root 'data\LAWindows.ico'   # trong data\: ban cu dang chay khoa file .ico o thu muc goc khi tu cap nhat
$logo = Join-Path $root 'data\logo.png'
if (-not (Test-Path $ico) -or ((Get-Item $logo).LastWriteTime -gt (Get-Item $ico).LastWriteTime)) { & (Join-Path $root 'tools\New-Icon.ps1') -Path $ico }

# 4. Thu muc chuong trinh
foreach ($d in 'lib', 'data') { Copy-Item (Join-Path $root $d) (Join-Path $stage $d) -Recurse }
foreach ($f in 'LAWindows.ps1', 'LAWindows-Cli.ps1', 'LAWindows-Setup.ps1', 'Start-LAWindows.cmd', 'README.md', 'PRIVACY.md', 'version.txt', 'LICENSE', 'CHANGELOG.md') {
    if (Test-Path (Join-Path $root $f)) { Copy-Item (Join-Path $root $f) $stage }
}
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
# Tu tao zip de ten muc dung dau "/" theo chuan (ZipFile cua .NET 4.x tren mot so may ghi "\").
function New-TWZip([string]$Source, [string]$Zip, [string]$Prefix) {
    $fs = [IO.File]::Create($Zip)
    $za = New-Object IO.Compression.ZipArchive $fs, ([IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($f in Get-ChildItem $Source -Recurse -File) {
            $rel = $Prefix + $f.FullName.Substring($Source.Length + 1).Replace('\', '/')
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($za, $f.FullName, $rel, [IO.Compression.CompressionLevel]::Optimal)
        }
    } finally { $za.Dispose(); $fs.Dispose() }
}
$zip = Join-Path $dist 'LAWindows.zip'
New-TWZip $stage $zip 'LAWindows/'
$appZip = Join-Path $dist 'app.zip'
New-TWZip $stage $appZip ''

# 5. LAWindows.exe (nhung app.zip, yeu cau quyen admin)
$manifest = Join-Path $root 'src\LAWindows.manifest'
Invoke-Csc @('/target:winexe', '/optimize+', '/codepage:65001', "/out:$dist\LAWindows.exe", "/win32icon:$ico", "/win32manifest:$manifest",
    "/resource:$appZip,app.zip", "/reference:$fx\System.IO.Compression.dll", '/reference:System.Windows.Forms.dll',
    (Join-Path $root 'src\Launcher.cs'), $verCs)
Remove-Item $appZip, $verCs

# 6. Ma kiem tra + ghi chu phien ban
Write-Sums
$notes = "LAWindows $version"
$cl = Join-Path $root 'CHANGELOG.md'
if (Test-Path $cl) {
    $txt = [IO.File]::ReadAllText($cl, [Text.Encoding]::UTF8)
    $m = [regex]::Match($txt, "(?ms)^##\s*\[?v?$([regex]::Escape($version))\]?[^\n]*\n(.*?)(?=^##\s|\z)")
    if ($m.Success) { $notes = $m.Groups[1].Value.Trim() }
}
[IO.File]::WriteAllText((Join-Path $dist 'release-notes.md'), $notes, (New-Object Text.UTF8Encoding $false))
Get-ChildItem $dist -File | ForEach-Object { Write-Host ('  {0,-18} {1,10:N0} byte' -f $_.Name, $_.Length) }
