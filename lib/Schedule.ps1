# LAWindows - Len lich don rac tu dong bang Task Scheduler.
# Tac vu chay voi quyen cao nhat nen ban sao chuong trinh duoc dat trong Program Files (chi admin sua duoc),
# tranh truong hop phan mem khac sua script trong thu muc nguoi dung de chiem quyen admin.

$script:TWTaskName = 'LAWindows Auto Clean'
$script:TWTaskPath = '\LAWindows\'

function Get-TWInstallDir { return (Join-Path $env:ProgramFiles 'LAWindows') }

function Install-TWProgramCopy {
    $dst = Get-TWInstallDir
    if ((Resolve-Path $script:TWRoot).Path.TrimEnd('\') -ieq $dst.TrimEnd('\')) { return $dst }
    Copy-TWAppFiles -From $script:TWRoot -To $dst
    Write-TWLog "Đã chép bản chạy tự động vào $dst"
    return $dst
}

# Doi ten TidyWin -> LAWindows: chuyen lich don rac cu sang ten moi, xoa loi tat va ban cai cu. Can quyen admin.
function Invoke-TWLegacyCleanup {
    param([string]$LegacyDir = (Join-Path $env:ProgramFiles 'TidyWin'), [string]$LegacyTaskPath = '\TidyWin\', [string]$LegacyTaskName = 'TidyWin Auto Clean',
        [string]$LegacyLink = (Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'TidyWin.lnk'))
    if (-not (Test-TWAdmin)) { return }
    $done = @()
    $old = if (Test-TWTaskFileMissing $LegacyTaskPath $LegacyTaskName) { $null } else { Get-ScheduledTask -TaskName $LegacyTaskName -TaskPath $LegacyTaskPath -ErrorAction SilentlyContinue }
    if ($old) {
        $pp = Join-Path $LegacyDir 'schedule-profile.json'
        $prof = $null; if (Test-Path -LiteralPath $pp) { try { $prof = Get-Content -LiteralPath $pp -Raw -Encoding UTF8 | ConvertFrom-Json } catch {} }
        if ($prof -and $prof.clean -and $prof.schedule) {
            Register-TWCleanSchedule -CleanIds @($prof.clean) -Frequency $prof.schedule.frequency -Day $prof.schedule.day -At (Get-Date $prof.schedule.at)
            $done += 'lịch dọn rác'
        }
        Unregister-ScheduledTask -TaskName $LegacyTaskName -TaskPath $LegacyTaskPath -Confirm:$false -ErrorAction SilentlyContinue
        try { $svc = New-Object -ComObject Schedule.Service; $svc.Connect(); $svc.GetFolder('\').DeleteFolder($LegacyTaskPath.Trim('\'), 0) } catch {}
    }
    if (Test-Path -LiteralPath $LegacyLink) { Remove-Item -LiteralPath $LegacyLink -Force -ErrorAction SilentlyContinue; $done += 'lối tắt Start Menu' }
    # Chi xoa khi dung la ban TidyWin cu (co TidyWin.ps1), khong phai thu muc trung ten cua phan mem khac
    if ((Test-Path -LiteralPath (Join-Path $LegacyDir 'TidyWin.ps1')) -and ((Resolve-Path $script:TWRoot).Path.TrimEnd('\') -ine $LegacyDir.TrimEnd('\'))) {
        Remove-Item -LiteralPath $LegacyDir -Recurse -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $LegacyDir) { Write-TWLog "Không xóa hết được $LegacyDir (file đang mở?)" 'WARN' }
        else { $done += "thư mục $LegacyDir" }
    }
    if ($done) { Write-TWLog "Đã chuyển từ TidyWin sang LAWindows: $($done -join ', ')" 'OK' }
}

function New-TWScheduleTrigger {
    param([ValidateSet('Daily', 'Weekly', 'Biweekly', 'Monthly')][string]$Frequency, [DayOfWeek]$Day = 'Sunday', [datetime]$At)
    switch ($Frequency) {
        'Daily' { return New-ScheduledTaskTrigger -Daily -At $At }
        'Weekly' { return New-ScheduledTaskTrigger -Weekly -WeeksInterval 1 -DaysOfWeek $Day -At $At }
        'Biweekly' { return New-ScheduledTaskTrigger -Weekly -WeeksInterval 2 -DaysOfWeek $Day -At $At }
        'Monthly' { return New-ScheduledTaskTrigger -Weekly -WeeksInterval 4 -DaysOfWeek $Day -At $At }
    }
}

function Register-TWCleanSchedule {
    param([string[]]$CleanIds, [string]$Frequency = 'Weekly', [DayOfWeek]$Day = 'Sunday', [datetime]$At = (Get-Date '12:00'))
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator để tạo lịch.' }
    if (-not $CleanIds) { throw 'Chưa chọn mục dọn rác nào.' }
    $dir = Install-TWProgramCopy
    $profilePath = Join-Path $dir 'schedule-profile.json'
    $prof = New-TWProfile -Name 'Lịch dọn rác tự động' -Clean $CleanIds
    $prof | Add-Member -NotePropertyName schedule -NotePropertyValue ([pscustomobject]@{ frequency = $Frequency; day = [string]$Day; at = $At.ToString('HH:mm') })
    Save-TWProfile $prof $profilePath

    $arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dir\LAWindows-Cli.ps1`" -Config `"$profilePath`" -Clean -Yes -Quiet"
    $action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg -WorkingDirectory $dir
    $trigger = New-TWScheduleTrigger -Frequency $Frequency -Day $Day -At $At
    # Chay duoi tai khoan hien tai (de don dung %TEMP%, cache trinh duyet cua ban), quyen cao nhat, chi khi dang dang nhap.
    $principal = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 2) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName $script:TWTaskName -TaskPath $script:TWTaskPath -Action $action -Trigger $trigger -Principal $principal -Settings $settings `
        -Description 'LAWindows: dọn rác tự động theo các mục đã chọn' -Force | Out-Null
    Write-TWLog "Đã tạo lịch dọn rác tự động ($Frequency, $Day, $($At.ToString('HH:mm'))) với $($CleanIds.Count) mục" 'OK'
}

# Get-ScheduledTask mat 0,5-1 giay (nap module CIM): xem file tac vu truoc, khong co thi khoi hoi.
function Test-TWTaskFileMissing([string]$TaskPath, [string]$TaskName) {
    if (-not (Test-TWAdmin) -or [Environment]::Is64BitProcess -ne [Environment]::Is64BitOperatingSystem) { return $false }
    return -not (Test-Path -LiteralPath "$env:WINDIR\System32\Tasks$TaskPath$TaskName")
}
function Get-TWCleanSchedule {
    if (Test-TWTaskFileMissing $script:TWTaskPath $script:TWTaskName) { return $null }
    # Hoi thang dich vu Task Scheduler (~50 ms) thay Get-ScheduledTask + Get-ScheduledTaskInfo
    try { $svc = New-Object -ComObject Schedule.Service; $svc.Connect(); $t = $svc.GetFolder($script:TWTaskPath.TrimEnd('\')).GetTask($script:TWTaskName) } catch { return $null }
    if (-not $t) { return $null }
    $date = { param($d) if ($d -and ([datetime]$d).Year -gt 2000) { [datetime]$d } }   # 1899 / 1999: chua co
    $prof = $null
    $pp = Join-Path (Get-TWInstallDir) 'schedule-profile.json'
    if (Test-Path -LiteralPath $pp) { try { $prof = Get-Content -LiteralPath $pp -Raw -Encoding UTF8 | ConvertFrom-Json } catch {} }
    return [pscustomobject]@{
        NextRun = (& $date $t.NextRunTime); LastRun = (& $date $t.LastRunTime); LastResult = $t.LastTaskResult
        Clean = @($(if ($prof) { $prof.clean })); Frequency = $(if ($prof -and $prof.schedule) { $prof.schedule.frequency }); Day = $(if ($prof -and $prof.schedule) { $prof.schedule.day }); At = $(if ($prof -and $prof.schedule) { $prof.schedule.at })
    }
}

function Unregister-TWCleanSchedule {
    if (Get-ScheduledTask -TaskName $script:TWTaskName -TaskPath $script:TWTaskPath -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $script:TWTaskName -TaskPath $script:TWTaskPath -Confirm:$false
    }
    $pp = Join-Path (Get-TWInstallDir) 'schedule-profile.json'
    if (Test-Path -LiteralPath $pp) { Remove-Item -LiteralPath $pp -Force }
    Write-TWLog 'Đã xóa lịch dọn rác tự động' 'OK'
}

function Start-TWCleanScheduleNow { Start-ScheduledTask -TaskName $script:TWTaskName -TaskPath $script:TWTaskPath; Write-TWLog 'Đã chạy lịch dọn rác ngay' }
