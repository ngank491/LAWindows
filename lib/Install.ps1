# LAWindows - Muc "Ung dung da cai" cua Windows va go LAWindows.
# File nay chay doc lap (khong can Common.ps1) de trinh go khong khoa file trong thu muc sap xoa.
$script:TWUninstKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\LAWindows'

function Get-TWInstallEntryVersion([string]$Key = $script:TWUninstKey) {
    return [string](Get-ItemProperty -LiteralPath $Key -Name DisplayVersion -ErrorAction SilentlyContinue).DisplayVersion
}

# Ghi muc LAWindows vao danh sach ung dung cua Windows (Cai dat > Ung dung, winget)
function Register-TWInstallEntry([string]$Dir, [string]$Key = $script:TWUninstKey) {
    $ver = [IO.File]::ReadAllText((Join-Path $Dir 'version.txt')).Trim()
    $v = [version]$ver
    $cmd = '"{0}" -NoProfile -ExecutionPolicy Bypass -File "{1}" -Uninstall' -f (Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'), (Join-Path $Dir 'LAWindows-Setup.ps1')
    $size = [int]((Get-ChildItem -LiteralPath $Dir -Recurse -File -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1KB)
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }
    $str = [ordered]@{
        DisplayName = 'LAWindows'; DisplayVersion = $ver; Publisher = 'Linh Anh Digital'; InstallLocation = $Dir
        DisplayIcon = (Join-Path $Dir 'data\LAWindows.ico'); UninstallString = $cmd; QuietUninstallString = "$cmd -Silent"
        URLInfoAbout = 'https://github.com/ngank491/LAWindows'
    }
    foreach ($n in $str.Keys) { New-ItemProperty -LiteralPath $Key -Name $n -Value $str[$n] -PropertyType String -Force -ErrorAction Stop | Out-Null }
    $num = [ordered]@{ VersionMajor = $v.Major; VersionMinor = $v.Minor; NoModify = 1; NoRepair = 1; EstimatedSize = $size }
    foreach ($n in $num.Keys) { New-ItemProperty -LiteralPath $Key -Name $n -Value $num[$n] -PropertyType DWord -Force -ErrorAction Stop | Out-Null }
    if (-not (Get-ItemProperty -LiteralPath $Key -Name InstallDate -ErrorAction SilentlyContinue)) {
        New-ItemProperty -LiteralPath $Key -Name InstallDate -Value (Get-Date).ToString('yyyyMMdd') -PropertyType String -Force | Out-Null
    }
}

# Chi coi la thu muc cai LAWindows khi dung ten va co du file cua chuong trinh
function Test-TWInstallFolder([string]$Dir) {
    if (-not $Dir -or (Split-Path $Dir.TrimEnd('\') -Leaf) -ne 'LAWindows') { return $false }
    foreach ($f in 'LAWindows.ps1', 'version.txt', 'lib\Common.ps1') { if (-not (Test-Path -LiteralPath (Join-Path $Dir $f))) { return $false } }
    return $true
}

# Dong LAWindows dang chay tu thu muc cai (cho tu dong 5 giay truoc)
function Stop-TWInstalledApp([string]$Dir) {
    $pat = @('LAWindows.ps1', 'LAWindows-Cli.ps1' | ForEach-Object { [regex]::Escape((Join-Path $Dir $_)) }) -join '|'
    for ($i = 0; $i -lt 10; $i++) {
        $run = @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue | Where-Object { $_.ProcessId -ne $PID -and [string]$_.CommandLine -match $pat })
        if (-not $run.Count) { return }
        Start-Sleep -Milliseconds 500
    }
    foreach ($p in $run) { Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Milliseconds 500
}

# Go LAWindows: lich don rac, loi tat, muc trong danh sach ung dung, thu muc chuong trinh. Giu ban sao luu va nhat ky.
function Remove-TWInstall {
    param(
        [Parameter(Mandatory)][string]$Dir,
        [string]$Key = $script:TWUninstKey,
        [string]$Shortcut = (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'LAWindows.lnk'),
        [string]$TaskPath = '\LAWindows\'
    )
    if ((Test-Path -LiteralPath $Dir) -and -not (Test-TWInstallFolder $Dir)) { throw "$Dir không phải thư mục cài LAWindows – không xóa." }
    Stop-TWInstalledApp $Dir
    Get-ScheduledTask -TaskPath $TaskPath -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false -ErrorAction SilentlyContinue
    try { $svc = New-Object -ComObject Schedule.Service; $svc.Connect(); $svc.GetFolder('\').DeleteFolder($TaskPath.Trim('\'), 0) } catch {}
    if (Test-Path -LiteralPath $Shortcut) { Remove-Item -LiteralPath $Shortcut -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $Dir) {
        Set-Location -LiteralPath $env:WINDIR; [Environment]::CurrentDirectory = $env:WINDIR
        for ($i = 0; $i -lt 6 -and (Test-Path -LiteralPath $Dir); $i++) {
            Remove-Item -LiteralPath $Dir -Recurse -Force -ErrorAction SilentlyContinue
            if (Test-Path -LiteralPath $Dir) { Start-Sleep -Milliseconds 700 }
        }
        if (Test-Path -LiteralPath $Dir) { throw "Không xóa được hết $Dir (file đang được dùng). Hãy khởi động lại máy rồi gỡ lại." }
    }
    # Xoa muc sau cung: neu buoc tren loi thi van con cho de go lai
    if (Test-Path -LiteralPath $Key) { Remove-Item -LiteralPath $Key -Recurse -Force -ErrorAction Stop }
}
