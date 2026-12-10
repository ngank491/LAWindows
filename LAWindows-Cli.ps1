<#
.SYNOPSIS
    LAWindows chế độ dòng lệnh: áp dụng một file cấu hình (xuất từ giao diện LAWindows) mà không cần mở giao diện.

.DESCRIPTION
    Mặc định chỉ IN RA những gì sẽ làm (chạy thử). Thêm -Yes để thực hiện thật.
    Cần quyền Administrator khi chạy thật.

.EXAMPLE
    # Xem trước toàn bộ việc sẽ làm
    powershell -ExecutionPolicy Bypass -File LAWindows-Cli.ps1 -Config may-van-phong.json -All

.EXAMPLE
    # Thực hiện: dọn rác + tinh chỉnh + cài phần mềm, không gỡ ứng dụng
    powershell -ExecutionPolicy Bypass -File LAWindows-Cli.ps1 -Config may-van-phong.json -Clean -Tweaks -Install -Yes

.NOTES
    Mã thoát: 0 = thành công, 1 = có mục lỗi, 2 = sai tham số / thiếu quyền.
    Gỡ ứng dụng từ dòng lệnh chỉ gỡ những ứng dụng gỡ im lặng được; ứng dụng cần bấm tay sẽ bị bỏ qua.
    -RemoveLeftovers chỉ xóa phần sót độ tin cậy Cao (file vào Thùng rác, registry có sao lưu).
#>
param(
    [Parameter(Mandatory = $true)][string]$Config,
    [switch]$Clean, [switch]$Tweaks, [switch]$Uninstall, [switch]$Install, [switch]$All,
    [switch]$Yes, [switch]$RemoveLeftovers, [switch]$NoRestorePoint, [switch]$Quiet
)

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. "$here\lib\Common.ps1"
. "$here\lib\Cleaner.ps1"
. "$here\lib\Uninstaller.ps1"
. "$here\lib\Tweaks.ps1"
. "$here\lib\AppInstaller.ps1"
. "$here\lib\Profile.ps1"
Initialize-TWEnvironment

$script:TWLogHandler = { param($line, $level) if (-not $Quiet) { $c = switch ($level) { 'ERROR' { 'Red' } 'WARN' { 'Yellow' } 'OK' { 'Green' } default { 'Gray' } }; Write-Host $line -ForegroundColor $c } }
function Say([string]$t, [string]$c = 'White') { if (-not $Quiet) { Write-Host $t -ForegroundColor $c } }

if ($All) { $Clean = $true; $Tweaks = $true; $Uninstall = $true; $Install = $true }
if (-not ($Clean -or $Tweaks -or $Uninstall -or $Install)) { Write-Host 'Chọn ít nhất một phần: -Clean, -Tweaks, -Uninstall, -Install hoặc -All' -ForegroundColor Red; exit 2 }
if ($Yes -and -not (Test-TWAdmin)) { Write-Host 'Cần chạy PowerShell bằng quyền Administrator khi dùng -Yes.' -ForegroundColor Red; exit 2 }

try { $p = Read-TWProfile $Config } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 2 }
$mode = if ($Yes) { 'THỰC HIỆN' } else { 'CHẠY THỬ (thêm -Yes để làm thật)' }
Write-TWLog "LAWindows CLI – cấu hình '$($p.name)' – $mode"
foreach ($w in (Test-TWProfile $p)) { Write-TWLog $w 'WARN' }
$errors = 0

# Diem khoi phuc truoc khi doi he thong
if ($Yes -and -not $NoRestorePoint -and (($Tweaks -and $p.tweaks.Count) -or ($Uninstall -and ($p.uninstallStore.Count + $p.uninstallWin32.Count)))) {
    [void](New-TWRestorePoint 'LAWindows CLI')
}

# ---------- Don rac ----------
if ($Clean -and $p.clean.Count) {
    Say "`n== Dọn rác ==" 'Cyan'
    $defs = @(Get-TWCleanerDefinitions | Where-Object { $p.clean -contains $_.id })
    $total = [long]0
    foreach ($d in $defs) {
        $scan = Invoke-TWCleanerScan $d
        if (-not $Yes) { Say ('  {0,-48} {1,10}  {2}' -f $d.name, (Format-TWSize $scan.Bytes), $scan.Note); $total += $scan.Bytes; continue }
        $res = Invoke-TWCleanerClean $d $scan
        $total += $res.Freed
        if ($res.Skipped) { Write-TWLog "$($d.name): $($res.Note)" 'WARN' }
    }
    Write-TWLog ("Dọn rác: {0} {1}" -f $(if ($Yes) { 'đã giải phóng' } else { 'có thể giải phóng' }), (Format-TWSize $total)) 'OK'
}

# ---------- Tinh chinh ----------
if ($Tweaks -and $p.tweaks.Count) {
    Say "`n== Tinh chỉnh ==" 'Cyan'
    $needExplorer = $false
    foreach ($t in @(Get-TWTweakDefinitions | Where-Object { $p.tweaks -contains $_.id })) {
        $st = Get-TWTweakStatus $t
        if (-not $Yes) { Say ('  {0,-60} hiện tại: {1}' -f $t.name, $st); continue }
        if ($st -eq 'Đã áp dụng') { Write-TWLog "Bỏ qua (đã áp dụng): $($t.name)"; continue }
        if (-not (Invoke-TWTweakApply $t)) { $errors++ }
        if ($t.restartExplorer) { $needExplorer = $true }
    }
    if ($needExplorer) { Write-TWLog 'Một số tinh chỉnh có hiệu lực sau khi đăng xuất hoặc khởi động lại Explorer.' 'WARN' }
}

# ---------- Go ung dung ----------
if ($Uninstall -and ($p.uninstallStore.Count + $p.uninstallWin32.Count)) {
    Say "`n== Gỡ ứng dụng ==" 'Cyan'
    $apps = @((Get-TWInstalledApps -IncludeStore) | ForEach-Object { $_ })
    $targets = @()
    foreach ($n in $p.uninstallStore) { $targets += @($apps | Where-Object { $_.Kind -eq 'Store' -and $_.PackageName -like $n }) }
    foreach ($n in $p.uninstallWin32) { $targets += @($apps | Where-Object { $_.Kind -eq 'Win32' -and $_.Name -like $n }) }
    if (-not $targets) { Write-TWLog 'Không có ứng dụng nào trong cấu hình đang được cài trên máy này.' }
    foreach ($a in $targets) {
        if ($a.Protected) { Write-TWLog "Bỏ qua ứng dụng được bảo vệ: $($a.Name)" 'WARN'; continue }
        if ($a.Kind -eq 'Win32') {
            $cmd = Get-TWUninstallCommand -App $a -Quiet $true
            if (-not $cmd.Quiet -or $a.Orphaned) { Write-TWLog "Bỏ qua (không gỡ im lặng được, hãy gỡ bằng giao diện): $($a.Name)" 'WARN'; continue }
        }
        if (-not $Yes) { Say "  sẽ gỡ: $($a.Name)  [$($a.InstallerType)]"; continue }
        $res = Uninstall-TWApp -App $a -Quiet $true
        if (-not $res.Success) { $errors++; continue }
        if ($RemoveLeftovers -and $a.Kind -eq 'Win32') {
            $remaining = @((Get-TWInstalledApps -IncludeSystem) | ForEach-Object { $_ })
            foreach ($lo in @(Find-TWLeftovers $a $remaining | Where-Object { $_.Selected })) { if (-not (Remove-TWLeftover $lo)) { $errors++ } }
        }
    }
}

# ---------- Cai phan mem ----------
if ($Install -and $p.install.Count) {
    Say "`n== Cài phần mềm (winget) ==" 'Cyan'
    $catalog = Get-TWAppCatalog
    $installed = @((Get-TWInstalledApps -IncludeStore) | ForEach-Object { $_ })
    foreach ($id in $p.install) {
        $entry = $catalog | Where-Object { $_.id -eq $id } | Select-Object -First 1
        $label = if ($entry) { $entry.name } else { $id }
        if ($entry -and (Test-TWCatalogInstalled $entry $installed)) { Write-TWLog "Đã có sẵn: $label"; continue }
        if (-not $Yes) { Say "  sẽ cài: $label ($id)"; continue }
        $r = Install-TWWingetPackage -Id $id
        if (-not $r.Success) { $errors++ }
    }
}

Write-TWLog ("Kết thúc – {0} lỗi" -f $errors) ($(if ($errors) { 'WARN' } else { 'OK' }))
if ($errors) { exit 1 } else { exit 0 }
