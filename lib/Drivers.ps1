# LAWindows - Don driver cu trong DriverStore.
# Chi xet driver cua hang thu ba (oemNN.inf). Trong moi nhom cung file .inf goc + cung hang + cung loai,
# giu ban moi nhat va moi ban dang duoc thiet bi su dung; cac ban cu con lai la ung vien xoa.
# Xoa bang "pnputil /delete-driver" KHONG kem /force: Windows tu choi neu driver van dang dung.

function Get-TWDriverPackages {
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator để đọc kho driver.' }
    $data = Invoke-TWBackground -Status 'Đang đọc kho driver (DriverStore)… có thể mất 10–30 giây' -Script {
        $inUse = @(Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue | Where-Object { $_.InfName } | ForEach-Object { $_.InfName.ToLowerInvariant() })
        # Win32_PnPSignedDriver chi liet ke thiet bi dang cam. Thiet bi da rut ra (USB LAN, cap COM...) van
        # giu driver: doc InfPath cua moi thiet bi trong khoa Class de khong danh dau nham la 'cu'.
        $classRoot = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class'
        foreach ($cls in @(Get-ChildItem $classRoot -ErrorAction SilentlyContinue)) {
            foreach ($dev in @(Get-ChildItem $cls.PSPath -ErrorAction SilentlyContinue)) {
                $inf = $null; try { $inf = $dev.GetValue('InfPath') } catch {}
                if ($inf -and $inf -match '^oem\d+\.inf$') { $inUse += $inf.ToLowerInvariant() }
            }
        }
        # Driver 'Extension' (Intel, Realtek...): nhieu ban cung gan vao mot thiet bi, WMI o tren khong liet ke.
        # Bo qua buoc nay thi cac ban do bi bao nham la 'cu' va Windows tu choi xoa.
        foreach ($d in @(Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue)) {
            try {
                $x = Invoke-CimMethod -InputObject $d -MethodName GetDeviceProperties -Arguments @{ devicePropertyKeys = [string[]]@('DEVPKEY_Device_ExtendedConfigurationIds') } -ErrorAction Stop
                foreach ($v in @($x.deviceProperties | ForEach-Object { $_.Data })) { if ("$v" -match '^(oem\d+\.inf):') { $inUse += $Matches[1].ToLowerInvariant() } }
            } catch {}
        }
        $drivers = @(Get-WindowsDriver -Online -ErrorAction Stop | ForEach-Object {
            [pscustomobject]@{ Driver = $_.Driver; OriginalFileName = $_.OriginalFileName; ProviderName = $_.ProviderName; ClassName = $_.ClassName; Version = $_.Version; Date = $_.Date }
        })
        [pscustomobject]@{ InUse = $inUse; Drivers = $drivers }
    }
    if (-not $data) { return @() }
    return Select-TWOldDrivers -Drivers $data[0].Drivers -InUse $data[0].InUse
}

function ConvertTo-TWVersion([string]$v) { $r = $null; if ([version]::TryParse(($v -replace '[^\d\.]', ''), [ref]$r)) { return $r }; return [version]'0.0' }

# Tach rieng de kiem thu duoc bang du lieu gia.
function Select-TWOldDrivers {
    param([object[]]$Drivers, [string[]]$InUse)
    $use = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($u in $InUse) { [void]$use.Add($u) }
    $out = New-Object System.Collections.Generic.List[object]
    $groups = $Drivers | Where-Object { $_.Driver -match '^oem\d+\.inf$' } |
        Group-Object { '{0}|{1}|{2}' -f [IO.Path]::GetFileName([string]$_.OriginalFileName).ToLowerInvariant(), $_.ProviderName, $_.ClassName }
    foreach ($g in $groups) {
        $sorted = @($g.Group | Sort-Object @{ Expression = { ConvertTo-TWVersion $_.Version }; Descending = $true }, @{ Expression = { $_.Date }; Descending = $true })
        for ($i = 0; $i -lt $sorted.Count; $i++) {
            $d = $sorted[$i]
            $folder = if ($d.OriginalFileName) { Split-Path -Parent ([string]$d.OriginalFileName) } else { '' }
            $isUsed = $use.Contains([string]$d.Driver)
            $state = if ($isUsed) { 'Đang dùng' } elseif ($i -eq 0) { 'Bản mới nhất' } else { 'Bản cũ – có thể xóa' }
            $out.Add([pscustomobject]@{
                Driver = [string]$d.Driver; Inf = [IO.Path]::GetFileName([string]$d.OriginalFileName); Provider = [string]$d.ProviderName
                Class = [string]$d.ClassName; Version = [string]$d.Version; Date = $d.Date; Folder = $folder
                InUse = $isUsed; Old = (-not $isUsed -and $i -gt 0); State = $state; GroupSize = $sorted.Count
            })
        }
    }
    return @($out | Sort-Object Class, Provider, Inf, @{ Expression = { ConvertTo-TWVersion $_.Version }; Descending = $true })
}

function Remove-TWDriverPackage($Pkg) {
    if (-not $Pkg.Old) { return [pscustomobject]@{ Success = $false; Message = 'Không phải bản cũ – bỏ qua' } }
    if ($Pkg.Driver -notmatch '^oem\d+\.inf$') { return [pscustomobject]@{ Success = $false; Message = 'Tên driver không hợp lệ' } }
    $o = & pnputil.exe /delete-driver $Pkg.Driver 2>&1
    $ok = ($LASTEXITCODE -in 0, 3010)   # 3010: da xoa, can khoi dong lai
    Write-TWLog ("pnputil /delete-driver {0} ({1} {2} {3}): {4}" -f $Pkg.Driver, $Pkg.Provider, $Pkg.Inf, $Pkg.Version, (($o | Out-String).Trim() -replace '\s+', ' ')) ($(if ($ok) { 'OK' } else { 'WARN' }))
    return [pscustomobject]@{ Success = $ok; Message = $(if ($ok) { 'Đã xóa' } else { 'Windows từ chối (có thể đang dùng)' }) }
}

# ================= Thiet bi thieu / loi driver =================
# Chi doc: hoi Windows cac thiet bi dang bao loi (dau cham than vang trong Device Manager) va card man hinh dang chay driver tam.
function Get-TWProblemDevices {
    $raw = @(Invoke-TWBackground -Status 'Đang kiểm tra thiết bị…' -Script {
        Get-CimInstance Win32_PnPEntity -Filter "ConfigManagerErrorCode <> 0 OR Service = 'BasicDisplay'" -ErrorAction Stop | ForEach-Object {
            [pscustomobject]@{ Name = [string]$_.Name; Class = [string]$_.PNPClass; Maker = [string]$_.Manufacturer; Code = [int]$_.ConfigManagerErrorCode
                Service = [string]$_.Service; Id = [string]$_.PNPDeviceID; HardwareIds = @($_.HardwareID | Where-Object { $_ }); CompatibleIds = @($_.CompatibleID | Where-Object { $_ }) }
        }
    })
    return @(Select-TWProblemDevices $raw)
}

# Tach rieng de kiem thu duoc bang du lieu gia.
function Select-TWProblemDevices([object[]]$Raw) {
    $out = foreach ($d in @($Raw)) {
        if (-not $d) { continue }
        $basic = $d.Code -eq 0 -and $d.Service -eq 'BasicDisplay' -and $d.Class -eq 'Display'   # nut 'Basic Display Driver' (lop System) luon co san, khong phai loi
        if (($d.Code -eq 0 -and -not $basic) -or $d.Code -eq 45) { continue }                    # 45: thiet bi da rut ra
        $e = Get-TWDeviceProblem $d.Code $basic
        $kind = Get-TWDeviceKind $d
        $vendor = Get-TWDeviceVendor $d
        # Thiet bi chua co driver thuong chi ten 'Unknown device' / 'PCI Device': ghep loai + hang cho de nhan ra
        $name = $d.Name
        if (-not $name -or $d.Code -eq 28 -and $name -match '^(unknown|pci|usb|sm bus|multimedia|network|ethernet|video|base system|other)\b.*(device|controller|unknown|peripheral)?$') {
            $name = (TT $kind) + $(if ($vendor) { " – $vendor" } else { '' }) + $(if ($d.Name) { " ($($d.Name))" } else { '' })
        }
        [pscustomobject]@{ Name = $name; Kind = $kind; Vendor = $vendor; Code = $d.Code; State = $e.State; Advice = $e.Advice; Rank = $e.Rank
            Id = $d.Id; HardwareId = $(if ($d.HardwareIds.Count) { [string]$d.HardwareIds[0] } else { $d.Id }); CanEnable = ($d.Code -eq 22) }
    }
    return @($out | Sort-Object Rank, Kind, Name)
}

# Ma loi cua Device Manager -> trang thai + cach xu ly. Rank: 0 thieu driver, 1 loi, 2 cho khoi dong lai, 3 dang bi tat
function Get-TWDeviceProblem([int]$Code, [bool]$Basic = $false) {
    $s = 'Lỗi thiết bị'; $r = 1; $a = 'Khởi động lại máy. Nếu vẫn lỗi, cài lại driver từ trang của hãng máy.'
    if ($Basic) { $s = 'Driver hiển thị tạm'; $r = 0; $a = 'Màn hình đang chạy bằng driver cơ bản của Windows nên chậm và sai độ phân giải. Cài driver card màn hình của Intel, AMD hoặc NVIDIA.' }
    else { switch ($Code) {
        { $_ -in 1, 28 } { $s = 'Thiếu driver'; $r = 0; $a = 'Bấm Cập nhật driver qua Windows, nếu không có thì tải ở trang của hãng máy.' }
        { $_ -in 3, 18, 19, 31, 32, 37, 39, 40, 41 } { $s = 'Driver lỗi'; $a = 'Driver hỏng hoặc không hợp máy. Cài lại driver từ trang của hãng máy rồi khởi động lại.' }
        10 { $s = 'Không khởi động được'; $a = 'Rút ra cắm lại (nếu là thiết bị ngoài) và khởi động lại máy. Vẫn lỗi thì cài lại driver.' }
        12 { $s = 'Xung đột tài nguyên'; $a = 'Thiết bị tranh chấp với thiết bị khác. Khởi động lại máy, cập nhật BIOS hoặc đổi khe cắm.' }
        { $_ -in 14, 21, 38, 54 } { $s = 'Chờ khởi động lại'; $r = 2; $a = 'Khởi động lại (Restart) máy để hoàn tất.' }
        22 { $s = 'Đang bị tắt'; $r = 3; $a = 'Có người đã tắt thiết bị này. Nếu cần dùng, bấm Bật thiết bị.' }
        24 { $s = 'Không tìm thấy thiết bị'; $a = 'Thiết bị lỏng, hỏng hoặc đã tháo. Kiểm tra lại cáp, khe cắm.' }
        29 { $s = 'Bị tắt trong BIOS'; $r = 3; $a = 'Thiết bị bị tắt trong BIOS/UEFI. Vào BIOS để bật lại nếu cần dùng.' }
        43 { $s = 'Thiết bị báo hỏng'; $a = 'Thiết bị tự báo lỗi cho Windows. Rút ra cắm lại cổng khác, cài lại driver; vẫn lỗi thì có thể hỏng phần cứng.' }
        48 { $s = 'Driver bị chặn'; $a = 'Windows chặn driver này vì gây lỗi. Tải bản mới hơn từ trang của hãng máy.' }
        52 { $s = 'Driver chưa ký số'; $a = 'Windows không tin driver này. Tải bản chính thức từ trang của hãng máy.' }
    } }
    return [pscustomobject]@{ State = $s; Advice = $a; Rank = $r }
}

# Loai thiet bi: lop cua Windows; thiet bi chua co driver thi doan theo ma lop PCI (CC_xxxx) / USB
function Get-TWDeviceKind($Device) {
    $map = @{ Net = 'Card mạng'; Display = 'Card màn hình'; MEDIA = 'Âm thanh'; AudioEndpoint = 'Âm thanh'; Bluetooth = 'Bluetooth'; USB = 'USB'; Printer = 'Máy in'; PrintQueue = 'Máy in'; Camera = 'Camera'; Image = 'Camera'
        HIDClass = 'Thiết bị nhập liệu'; Keyboard = 'Bàn phím'; Mouse = 'Chuột'; Monitor = 'Màn hình'; DiskDrive = 'Ổ đĩa'; HDC = 'Bộ điều khiển ổ đĩa'; SCSIAdapter = 'Bộ điều khiển ổ đĩa'; Biometric = 'Vân tay, khuôn mặt'
        Ports = 'Cổng COM / LPT'; Battery = 'Pin'; System = 'Bo mạch chủ'; Firmware = 'Bo mạch chủ'; SecurityDevices = 'Chip bảo mật TPM' }
    if ($Device.Class -and $map.ContainsKey($Device.Class)) { return $map[$Device.Class] }
    $ids = (@($Device.HardwareIds) + @($Device.CompatibleIds)) -join ' '
    if ($ids -match 'CC_([0-9A-F]{4})') {
        switch -Regex ($Matches[1]) {
            '^0280' { return 'Card mạng Wi-Fi' }
            '^02'   { return 'Card mạng' }
            '^03'   { return 'Card màn hình' }
            '^04'   { return 'Âm thanh' }
            '^01'   { return 'Bộ điều khiển ổ đĩa' }
            '^0C03' { return 'USB' }
            '^0D'   { return 'Card mạng Wi-Fi' }
            '^(05|06|07|08|0C|11)' { return 'Bo mạch chủ' }
        }
    }
    if ($ids -match 'USB\\Class_(\w\w)') {
        switch ($Matches[1].ToUpperInvariant()) { 'E0' { return 'Bluetooth' } '01' { return 'Âm thanh' } '07' { return 'Máy in' } '0E' { return 'Camera' } '03' { return 'Thiết bị nhập liệu' } '08' { return 'Ổ đĩa' } }
    }
    if ($Device.Id -like 'ACPI\*') { return 'Bo mạch chủ' }
    if ($Device.Id -like 'USB\*') { return 'Thiết bị USB' }
    return 'Thiết bị khác'
}
function Get-TWDeviceVendor($Device) {
    $map = @{ '8086' = 'Intel'; '8087' = 'Intel'; '10DE' = 'NVIDIA'; '1002' = 'AMD'; '1022' = 'AMD'; '10EC' = 'Realtek'; '0BDA' = 'Realtek'; '14E4' = 'Broadcom'; '0A5C' = 'Broadcom'; '168C' = 'Qualcomm Atheros'; '0CF3' = 'Qualcomm Atheros'
        '17CB' = 'Qualcomm'; '14C3' = 'MediaTek'; '0E8D' = 'MediaTek'; '1814' = 'Ralink'; '148F' = 'Ralink'; '1B21' = 'ASMedia'; '1106' = 'VIA'; '1217' = 'O2 Micro'; '197B' = 'JMicron'; '03F0' = 'HP'; '04A9' = 'Canon'; '04B8' = 'Epson'; '04F9' = 'Brother'; '046D' = 'Logitech' }
    if ((@($Device.HardwareIds) + $Device.Id) -join ' ' -match '(?:VEN|VID)_([0-9A-F]{4})' -and $map.ContainsKey($Matches[1].ToUpperInvariant())) { return $map[$Matches[1].ToUpperInvariant()] }
    if ($Device.Maker -and $Device.Maker -notmatch '^\(|^(standard|generic|unknown)') { return $Device.Maker }
    return ''
}

# Kho driver chinh thuc cua Microsoft, tim theo ma phan cung (chi gui ma hang + ma san pham, khong co so serial)
function Get-TWDriverCatalogUrl([string]$HardwareId) {
    $k = if ($HardwareId -match '^((?:PCI|HDAUDIO|ACPI)\\.*?VEN_\w{3,4}&DEV_\w{4})') { $Matches[1] -replace 'FUNC_\w+&', '' }
         elseif ($HardwareId -match '^(USB\\VID_[0-9A-F]{4}&PID_[0-9A-F]{4})') { $Matches[1] }
         elseif ($HardwareId -match '^(\w+\\[A-Z]{3,4}[0-9A-F]{4})(\\|$)') { $Matches[1] }
         else { return $null }
    return 'https://www.catalog.update.microsoft.com/Search.aspx?q=' + [uri]::EscapeDataString($k)
}

function Enable-TWDevice([string]$Id) {
    $r = @(Invoke-TWBackground -Status 'Đang bật thiết bị…' -Arguments @($Id) -Script { try { Enable-PnpDevice -InstanceId $args[0] -Confirm:$false -ErrorAction Stop; 'ok' } catch { $_.Exception.Message } })
    if ($r -notcontains 'ok') { throw $(if ($r) { [string]$r[-1] } else { 'Đã dừng' }) }
    Write-TWLog "Đã bật thiết bị $Id" 'OK'
}
# Nhu 'Scan for hardware changes' trong Device Manager: Windows tu gan driver co san trong may
function Invoke-TWDeviceRescan {
    $r = @(Invoke-TWBackground -Status 'Đang dò lại phần cứng…' -Script { $o = & pnputil.exe /scan-devices 2>&1; [pscustomobject]@{ Code = $LASTEXITCODE; Text = ($o | Out-String).Trim() } }) | Select-Object -Last 1
    if (-not $r) { throw 'Đã dừng' }
    if ($r.Code -notin 0, 3010) { throw "Bản Windows này không hỗ trợ dò bằng lệnh. Hãy mở Device Manager, chọn Action › Scan for hardware changes. (pnputil: $($r.Code))" }
    Write-TWLog 'Đã dò lại phần cứng' 'OK'
}
