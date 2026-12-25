# LAWindows - Thong tin may, suc khoe o dia / pin va goi y nang cap cho may yeu (chi doc).

# Doc du lieu tho (chay o runspace nen vi WMI co the mat 1-3 giay tren may yeu).
$script:TWSysInfoCollector = {
    $o = [ordered]@{}
    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $o.Model = ('{0} {1}' -f $cs.Manufacturer, $cs.Model).Trim()
    $o.RamTotal = [long]$cs.TotalPhysicalMemory
    $o.RamFree = [long]$os.FreePhysicalMemory * 1KB
    $o.Boot = $os.LastBootUpTime
    $o.Cpu = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors, LoadPercentage, MaxClockSpeed)
    $o.RamModules = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue | Select-Object Capacity, Speed, ConfiguredClockSpeed, SMBIOSMemoryType)
    $o.RamSlots = [int](@(Get-CimInstance Win32_PhysicalMemoryArray -ErrorAction SilentlyContinue | Measure-Object MemoryDevices -Sum).Sum)
    $o.Gpu = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Select-Object Name, DriverVersion, AdapterRAM)
    $o.Disks = @()
    try {
        # Doc thang lop CIM (khong nap module Storage, nhanh hon 1-2 giay). Gia tri la so, hoac chu neu module da nap.
        $ns = 'root/Microsoft/Windows/Storage'
        $nameOf = { param($v, $map) $n = 0; if ([int]::TryParse([string]$v, [ref]$n)) { if ($map[$n]) { $map[$n] } else { 'Unknown' } } else { [string]$v } }
        $media = @{ 3 = 'HDD'; 4 = 'SSD'; 5 = 'SCM'; 0 = 'Unspecified' }; $health = @{ 0 = 'Healthy'; 1 = 'Warning'; 2 = 'Unhealthy' }
        $bus = @{ 1 = 'SCSI'; 2 = 'ATAPI'; 3 = 'ATA'; 4 = '1394'; 5 = 'SSA'; 6 = 'Fibre Channel'; 7 = 'USB'; 8 = 'RAID'; 9 = 'iSCSI'; 10 = 'SAS'; 11 = 'SATA'; 12 = 'SD'; 13 = 'MMC'; 15 = 'File Backed Virtual'; 16 = 'Spaces'; 17 = 'NVMe' }
        $sysDisk = (Get-CimInstance -Namespace $ns -ClassName MSFT_Partition -Filter "DriveLetter='$($env:SystemDrive.Substring(0, 1))'" -ErrorAction Stop | Select-Object -First 1).DiskNumber
        $o.Disks = @(Get-CimInstance -Namespace $ns -ClassName MSFT_PhysicalDisk -ErrorAction Stop | ForEach-Object {
            $rc = $null; try { $rc = Get-CimAssociatedInstance -InputObject $_ -ResultClassName MSFT_StorageReliabilityCounter -ErrorAction Stop | Select-Object -First 1 } catch {}
            [pscustomobject]@{ Name = $_.FriendlyName; Media = (& $nameOf $_.MediaType $media); Bus = (& $nameOf $_.BusType $bus); Size = [long]$_.Size; Health = (& $nameOf $_.HealthStatus $health)
                IsSystem = ([string]$_.DeviceId -eq [string]$sysDisk); Temp = $(if ($rc) { $rc.Temperature }); Wear = $(if ($rc) { $rc.Wear }); Hours = $(if ($rc) { $rc.PowerOnHours })
                ReadErr = $(if ($rc) { $rc.ReadErrorsUncorrected }) }
        })
    } catch {}
    $o.Volumes = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue | Select-Object DeviceID, Size, FreeSpace, VolumeName)
    $o.Battery = $null
    if (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue) {
        $design = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction SilentlyContinue)[0].DesignedCapacity
        $full = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue)[0].FullChargedCapacity
        $o.Battery = [pscustomobject]@{ Design = $design; Full = $full }
    }
    [pscustomobject]$o
}

function New-TWInfoItem([string]$Group, [string]$Name, [string]$Value, [string]$Level = 'Thông tin', [string]$Advice = '') {
    return [pscustomobject]@{ Group = $Group; Name = $Name; Value = $Value; Level = $Level; Advice = $Advice }
}

# Tra ve danh sach muc: Group, Name, Value, Level (Tốt | Thông tin | Nên xem | Cần xử lý), Advice.
function Get-TWSystemReport {
    param($Raw, [int]$StartupCount = -1)
    if (-not $Raw) { $Raw = @(Invoke-TWBackground -Script $script:TWSysInfoCollector -Status 'Đang đọc thông tin máy…')[0] }
    $L = New-Object System.Collections.Generic.List[object]
    $L.Add((New-TWInfoItem 'Máy' 'Hệ điều hành' (Get-TWWindowsCaption)))
    if ($Raw.Model) { $L.Add((New-TWInfoItem 'Máy' 'Tên máy / hãng' $Raw.Model)) }
    if ($Raw.Boot) {
        $up = (Get-Date) - $Raw.Boot
        $lv = if ($up.TotalDays -ge 7) { 'Nên xem' } else { 'Tốt' }
        $L.Add((New-TWInfoItem 'Máy' 'Chạy liên tục' ('{0} ngày {1} giờ' -f [int][Math]::Floor($up.TotalDays), $up.Hours) $lv $(if ($lv -ne 'Tốt') { 'Khởi động lại máy để giải phóng bộ nhớ và hoàn tất bản cập nhật Windows.' })))
    }
    foreach ($c in $Raw.Cpu) {
        $cores = [int]$c.NumberOfCores; $thr = [int]$c.NumberOfLogicalProcessors
        $lv = if ($thr -le 2) { 'Cần xử lý' } elseif ($thr -le 4) { 'Nên xem' } else { 'Tốt' }
        $L.Add((New-TWInfoItem 'CPU' ([string]$c.Name).Trim() ('{0} nhân / {1} luồng, {2:N1} GHz' -f $cores, $thr, ($c.MaxClockSpeed / 1000.0)) $lv $(if ($lv -ne 'Tốt') { 'CPU yếu: tắt bớt chương trình khởi động, dùng trình duyệt nhẹ, áp dụng tinh chỉnh ★ ở tab Tối ưu.' })))
    }
    $ramGb = $Raw.RamTotal / 1GB
    $usedPct = if ($Raw.RamTotal) { 100.0 * ($Raw.RamTotal - $Raw.RamFree) / $Raw.RamTotal } else { 0 }
    $mods = @($Raw.RamModules)
    $speed = ($mods | Where-Object { $_.ConfiguredClockSpeed } | Select-Object -First 1).ConfiguredClockSpeed
    $freeSlots = [Math]::Max(0, $Raw.RamSlots - $mods.Count)
    $ramText = '{0:N1} GB ({1} thanh{2}), đang dùng {3:N0} %' -f $ramGb, $mods.Count, $(if ($speed) { ", $speed MT/s" } else { '' }), $usedPct
    $ramLv = if ($ramGb -lt 3.5) { 'Cần xử lý' } elseif ($ramGb -lt 7) { 'Nên xem' } else { 'Tốt' }   # 8 GB thuc te hien ~7.7 GB
    $ramAdv = switch ($ramLv) {
        'Cần xử lý' { "RAM quá ít cho Windows 10/11. Nâng lên ít nhất 8 GB$(if ($freeSlots) { " (còn $freeSlots khe trống)" })." }
        'Nên xem' { "Nên nâng lên 8–16 GB nếu hay mở nhiều tab trình duyệt$(if ($freeSlots) { " (còn $freeSlots khe trống)" })." }
        default { '' }
    }
    $L.Add((New-TWInfoItem 'Bộ nhớ' 'RAM' $ramText $ramLv $ramAdv))
    if ($ramLv -eq 'Tốt' -and $usedPct -ge 85) { $L.Add((New-TWInfoItem 'Bộ nhớ' 'RAM đang dùng' ('{0:N0} %' -f $usedPct) 'Nên xem' 'RAM gần đầy: đóng bớt ứng dụng/tab, tắt chương trình khởi động không cần.')) }
    foreach ($g in $Raw.Gpu) { $L.Add((New-TWInfoItem 'Đồ họa' ([string]$g.Name) ("Driver $($g.DriverVersion)"))) }

    foreach ($d in $Raw.Disks) {
        $kind = switch ($d.Media) { 'SSD' { 'SSD' } 'HDD' { 'HDD (ổ cơ)' } default { 'Không rõ loại' } }
        $txt = '{0}, {1}, {2}{3}' -f $kind, $d.Bus, (Format-TWSize $d.Size), $(if ($d.IsSystem) { ' – ổ chứa Windows' } else { '' })
        $lv = 'Tốt'; $adv = ''
        if ($d.IsSystem -and $d.Media -eq 'HDD') { $lv = 'Cần xử lý'; $adv = 'Windows đang chạy trên ổ cơ (HDD). Thay sang SSD là nâng cấp hiệu quả nhất cho máy yếu: mở máy và ứng dụng nhanh gấp nhiều lần.' }
        if ($d.Health -and $d.Health -ne 'Healthy') { $lv = 'Cần xử lý'; $adv = "Ổ báo tình trạng '$($d.Health)'. Sao lưu dữ liệu ngay và chuẩn bị thay ổ." }
        $L.Add((New-TWInfoItem 'Ổ đĩa' ([string]$d.Name) $txt $lv $adv))
        $extra = @()
        if ($null -ne $d.Temp -and $d.Temp -gt 0) { $extra += "nhiệt độ $($d.Temp)°C" }
        if ($null -ne $d.Wear) { $extra += "hao mòn $($d.Wear) %" }
        if ($d.Hours) { $extra += ('đã chạy {0:N0} giờ' -f $d.Hours) }
        if ($d.ReadErr -gt 0) { $extra += ('{0:N0} lỗi đọc không sửa được' -f $d.ReadErr) }
        if ($extra) {
            # Lỗi đọc: một số ổ cơ (nhất là Seagate) báo số này không chuẩn, nên chỉ "Nên xem" khi ổ vẫn báo Healthy.
            # Ổ báo hỏng thật đã được đánh "Cần xử lý" ở dòng trên (HealthStatus).
            $hot = $d.Temp -ge 70; $worn = $d.Wear -ge 90
            $lv2 = if ($hot -or $worn) { 'Cần xử lý' } elseif (($d.Wear -ge 70) -or ($d.Temp -ge 60) -or ($d.ReadErr -gt 0)) { 'Nên xem' } else { 'Tốt' }
            $why = @()
            if ($d.Wear -ge 70) { $why += (TT 'ổ đã hao mòn nhiều') }
            if ($d.Temp -ge 60) { $why += (TT 'ổ đang quá nóng (nên dưới 50°C)') }
            if ($d.ReadErr -gt 0) { $why += (TT 'ổ đã ghi nhận lỗi đọc') }
            $adv2 = if ($lv2 -ne 'Tốt') { "Do $($why -join ', '): sao lưu dữ liệu quan trọng$(if ($d.ReadErr -gt 0 -and -not ($hot -or $worn)) { '; nếu số lỗi đọc tăng dần qua các lần kiểm tra thì chuẩn bị thay ổ' })." } else { '' }
            $L.Add((New-TWInfoItem 'Ổ đĩa' "  └ Sức khỏe" ($extra -join ', ') $lv2 $adv2))
        }
    }
    if (-not $Raw.Disks) { $L.Add((New-TWInfoItem 'Ổ đĩa' 'Sức khỏe ổ' 'Cần quyền Administrator để đọc' 'Thông tin')) }
    foreach ($v in $Raw.Volumes) {
        if (-not $v.Size) { continue }
        $pct = 100.0 * $v.FreeSpace / $v.Size
        $lv = if ($pct -lt 10) { 'Cần xử lý' } elseif ($pct -lt 20) { 'Nên xem' } else { 'Tốt' }
        $L.Add((New-TWInfoItem 'Ổ đĩa' $(if ($v.VolumeName) { "Ổ đĩa $($v.DeviceID) $($v.VolumeName)" } else { "Ổ đĩa $($v.DeviceID)" }) ('trống {0} / {1} ({2:N0} %)' -f (Format-TWSize $v.FreeSpace), (Format-TWSize $v.Size), $pct) $lv $(if ($lv -ne 'Tốt') { 'Ổ sắp đầy làm Windows chậm và lỗi cập nhật: dùng tab Dọn rác, Dung lượng và File trùng & lớn.' })))
    }
    if ($Raw.Battery -and $Raw.Battery.Design -gt 0 -and $Raw.Battery.Full -gt 0) {
        $h = 100.0 * $Raw.Battery.Full / $Raw.Battery.Design
        $lv = if ($h -lt 50) { 'Cần xử lý' } elseif ($h -lt 70) { 'Nên xem' } else { 'Tốt' }
        $L.Add((New-TWInfoItem 'Pin' 'Độ chai pin' ('còn {0:N0} % dung lượng thiết kế' -f [Math]::Min(100, $h)) $lv $(if ($lv -ne 'Tốt') { 'Pin đã chai nhiều, nên thay pin nếu hay dùng không cắm sạc.' })))
    }
    if ($StartupCount -ge 0) {
        $lv = if ($StartupCount -gt 12) { 'Cần xử lý' } elseif ($StartupCount -gt 7) { 'Nên xem' } else { 'Tốt' }
        $L.Add((New-TWInfoItem 'Phần mềm' 'Chương trình chạy cùng Windows' "$StartupCount đang bật" $lv $(if ($lv -ne 'Tốt') { 'Tắt bớt ở tab Khởi động để máy mở nhanh hơn và đỡ tốn RAM.' })))
    }
    return @($L | ForEach-Object { $_ })
}

function Export-TWSystemReport($Items, [string]$Path) {
    $lines = @("Báo cáo LAWindows – $(Get-Date -Format 'dd/MM/yyyy HH:mm')", '')
    foreach ($g in ($Items | Group-Object Group)) {
        $lines += "[$($g.Name)]"
        foreach ($i in $g.Group) { $lines += ('  {0}: {1}{2}' -f $i.Name.Trim(), $i.Value, $(if ($i.Level -in 'Nên xem', 'Cần xử lý') { "  ⇒ $($i.Level)" } else { '' })) }
        $lines += ''
    }
    $adv = @($Items | Where-Object { $_.Advice } | ForEach-Object { '  • ' + $_.Advice })
    if ($adv) { $lines += 'Gợi ý:'; $lines += $adv }
    [IO.File]::WriteAllLines($Path, $lines, (New-Object Text.UTF8Encoding $true))
}
