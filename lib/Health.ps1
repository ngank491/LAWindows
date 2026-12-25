# LAWindows - Tong quan: cham diem suc khoe may va goi y viec can lam.
# Get-TWHealthFacts thu thap so lieu (chi doc); Get-TWHealthScore tinh diem tu so lieu (tach rieng de kiem thu).

function Get-TWHealthFacts {
    param([long]$JunkBytes = -1, [int]$StartupCount = -1)
    $f = @{ JunkBytes = $JunkBytes; StartupCount = $StartupCount; Admin = (Test-TWAdmin) }
    $mem = Get-TWMemoryStatus
    $f.RamTotal = $mem.Total; $f.RamLoad = $mem.Load
    try { $sd = New-Object IO.DriveInfo $env:SystemDrive; $f.SysFree = $sd.AvailableFreeSpace; $f.SysTotal = $sd.TotalSize } catch { $f.SysFree = -1; $f.SysTotal = -1 }
    try { $f.UptimeDays = ((Get-Date) - (Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime).TotalDays } catch { $f.UptimeDays = -1 }
    $f.FastStartup = ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -ErrorAction SilentlyContinue).HiberbootEnabled -eq 1)
    try { $ssd = Test-TWPathOnSsd $env:SystemDrive; $f.SystemHdd = $(if ($null -eq $ssd) { $null } else { -not $ssd }) } catch { $f.SystemHdd = $null }
    try { $f.Schedule = [bool](Get-TWCleanSchedule) } catch { $f.Schedule = $false }
    try { $f.UpdatePausedUntil = Get-TWUpdatePause } catch { $f.UpdatePausedUntil = $null }
    try { $f.MissingPrereqs = @(Get-TWMissingEssentials) } catch { $f.MissingPrereqs = $null }
    try { $f.DeviceProblems = @(Get-TWProblemDevices | Where-Object { $_.Rank -lt 3 } | ForEach-Object { $_.Name }) } catch { $f.DeviceProblems = $null }
    return $f
}

function New-TWHealthItem([string]$Title, [string]$Value, [string]$Level, [string]$Advice, [string]$Tab, [int]$Penalty) {
    [pscustomobject]@{ Title = $Title; Value = $Value; Level = $Level; Advice = $Advice; Tab = $Tab; Penalty = $Penalty }
}

function Get-TWHealthScore([hashtable]$Facts) {
    $items = New-Object System.Collections.Generic.List[object]
    if ($Facts.JunkBytes -ge 0) {
        $j = $Facts.JunkBytes; $txt = "$(Format-TWSize $j) có thể dọn"
        if ($j -ge 1GB) { $items.Add((New-TWHealthItem 'File rác' $txt 'Cần xử lý' 'Bấm Tối ưu 1 chạm hoặc vào tab Dọn rác để giải phóng ổ đĩa.' 'TabClean' 15)) }
        elseif ($j -ge 300MB) { $items.Add((New-TWHealthItem 'File rác' $txt 'Nên xem' 'Dọn rác để lấy lại dung lượng.' 'TabClean' 7)) }
        else { $items.Add((New-TWHealthItem 'File rác' $txt 'Tốt' '' 'TabClean' 0)) }
    }
    if ($Facts.SysTotal -gt 0) {
        $pct = [Math]::Round($Facts.SysFree * 100.0 / $Facts.SysTotal)
        $txt = "Ổ $($env:SystemDrive) còn trống $(Format-TWSize $Facts.SysFree) ($pct %)"
        if ($pct -lt 10 -or $Facts.SysFree -lt 10GB) { $items.Add((New-TWHealthItem 'Ổ hệ thống' $txt 'Cần xử lý' 'Ổ Windows gần đầy làm máy chậm và lỗi cập nhật. Dọn rác, xem tab Dung lượng và File trùng & lớn.' 'TabDisk' 25)) }
        elseif ($pct -lt 20) { $items.Add((New-TWHealthItem 'Ổ hệ thống' $txt 'Nên xem' 'Nên giữ ổ Windows trống trên 20 %.' 'TabDisk' 10)) }
        else { $items.Add((New-TWHealthItem 'Ổ hệ thống' $txt 'Tốt' '' 'TabDisk' 0)) }
    }
    if ($Facts.StartupCount -ge 0) {
        $n = $Facts.StartupCount; $txt = "$n chương trình chạy cùng Windows"
        if ($n -gt 10) { $items.Add((New-TWHealthItem 'Khởi động' $txt 'Cần xử lý' 'Tắt bớt chương trình khởi động để mở máy nhanh hơn.' 'TabStartup' 15)) }
        elseif ($n -gt 6) { $items.Add((New-TWHealthItem 'Khởi động' $txt 'Nên xem' 'Xem và tắt chương trình khởi động không cần.' 'TabStartup' 7)) }
        else { $items.Add((New-TWHealthItem 'Khởi động' $txt 'Tốt' '' 'TabStartup' 0)) }
    }
    if ($Facts.RamTotal -gt 0) {
        $txt = "$(Format-TWSize $Facts.RamTotal), đang dùng $($Facts.RamLoad) %"
        if ($Facts.RamLoad -ge 90) { $items.Add((New-TWHealthItem 'Bộ nhớ RAM' $txt 'Cần xử lý' 'RAM gần đầy: xem tab Tiến trình để đóng chương trình nặng hoặc giải phóng RAM.' 'TabProc' 12)) }
        elseif ($Facts.RamLoad -ge 80) { $items.Add((New-TWHealthItem 'Bộ nhớ RAM' $txt 'Nên xem' 'RAM khá đầy: đóng bớt tab trình duyệt, chương trình không dùng.' 'TabProc' 6)) }
        elseif ($Facts.RamTotal -lt 3.5GB) { $items.Add((New-TWHealthItem 'Bộ nhớ RAM' $txt 'Nên xem' 'Máy ít RAM: nên nâng lên 8 GB và chọn "gợi ý cho máy yếu" ở tab Tối ưu.' 'TabTweaks' 5)) }
        else { $items.Add((New-TWHealthItem 'Bộ nhớ RAM' $txt 'Tốt' '' 'TabProc' 0)) }
    }
    if ($Facts.SystemHdd -eq $true) { $items.Add((New-TWHealthItem 'Ổ chứa Windows' 'Ổ cứng HDD (ổ cơ)' 'Nên xem' 'Thay ổ SSD là cách tăng tốc rõ nhất. Trước mắt có thể tắt SysMain ở tab Dịch vụ & Windows Update.' 'TabSvc' 8)) }
    elseif ($Facts.SystemHdd -eq $false) { $items.Add((New-TWHealthItem 'Ổ chứa Windows' 'SSD' 'Tốt' '' 'TabSys' 0)) }
    if ($Facts.UptimeDays -ge 0) {
        $d = [Math]::Floor($Facts.UptimeDays)
        $txt = if ($d -ge 1) { "$d ngày chưa Restart" } else { 'Đã Restart trong hôm nay' }
        $fs = if ($Facts.FastStartup -and $d -ge 1) { ' Máy bật Fast Startup nên Tắt máy rồi bật lại không tính là khởi động lại – hãy chọn Restart.' } else { '' }
        if ($Facts.UptimeDays -ge 7) { $items.Add((New-TWHealthItem 'Khởi động lại' $txt 'Nên xem' ('Khởi động lại (Restart) để Windows dọn bộ nhớ và hoàn tất cập nhật.' + $fs) '' 5)) }
        else { $items.Add((New-TWHealthItem 'Khởi động lại' $txt 'Tốt' $fs.Trim() '' 0)) }
    }
    if ($null -ne $Facts.MissingPrereqs) {
        $mp = @($Facts.MissingPrereqs)
        if ($mp.Count) { $items.Add((New-TWHealthItem 'Thành phần Windows' "Thiếu $($mp -join ', ')" 'Nên xem' 'Nhiều phần mềm cần các thư viện này mới chạy được. Cài ở Thư viện phần mềm › Thành phần Windows.' 'TabPrereq' 5)) }
        else { $items.Add((New-TWHealthItem 'Thành phần Windows' 'Đủ thư viện cần thiết' 'Tốt' '' 'TabPrereq' 0)) }
    }
    if ($null -ne $Facts.DeviceProblems) {
        $dp = @($Facts.DeviceProblems)
        if ($dp.Count) { $items.Add((New-TWHealthItem 'Thiết bị & driver' "$($dp.Count) thiết bị thiếu hoặc lỗi driver" 'Nên xem' 'Xem từng thiết bị và cách sửa ở Sửa lỗi › Thiết bị & driver.' 'TabDevices' 6)) }
        else { $items.Add((New-TWHealthItem 'Thiết bị & driver' 'Mọi thiết bị đều chạy bình thường' 'Tốt' '' 'TabDevices' 0)) }
    }
    if ($Facts.Schedule) { $items.Add((New-TWHealthItem 'Dọn rác tự động' 'Đã đặt lịch' 'Tốt' '' 'TabClean' 0)) }
    else { $items.Add((New-TWHealthItem 'Dọn rác tự động' 'Chưa đặt lịch' 'Thông tin' 'Đặt lịch ở tab Dọn rác để máy luôn gọn.' 'TabClean' 0)) }
    if ($Facts.UpdatePausedUntil) { $items.Add((New-TWHealthItem 'Windows Update' "Đang tạm dừng đến $(([datetime]$Facts.UpdatePausedUntil).ToString('dd/MM/yyyy'))" 'Thông tin' 'Nhớ cho cập nhật chạy lại để nhận bản vá bảo mật.' 'TabSvc' 0)) }
    if (-not $Facts.Admin) { $items.Add((New-TWHealthItem 'Quyền Administrator' 'Không có' 'Nên xem' 'Mở LAWindows bằng quyền Administrator để dọn được rác hệ thống và dùng đủ tính năng.' '' 0)) }

    $score = 100; foreach ($i in $items) { $score -= $i.Penalty }
    $score = [Math]::Max(0, [Math]::Min(100, $score))
    $level = if ($score -ge 85) { 'Tốt' } elseif ($score -ge 65) { 'Khá' } else { 'Cần tối ưu' }
    return [pscustomobject]@{ Score = $score; Level = $level; Items = $items.ToArray() }
}
