# LAWindows - Dashboard: thong tin phan cung, he dieu hanh, mang, o dia (chi doc) va muc dung CPU / RAM / GPU.

# Doc thong tin tinh (chay o runspace nen). Toi uu cho may yeu:
# - mot phien CIM dung chung, chi lay cot can (Win32_Processor day du mat ~1 giay vi tinh % tai, chon cot thi ~10 ms);
# - card mang doc bang .NET thay Get-NetAdapter / Get-NetIPAddress (nap module mat 1-2 giay);
# - o dia doc thang lop CIM Storage + DriveInfo thay Get-Disk / Get-Partition / Get-Volume (nhanh gap ~5 lan).
$script:TWDashCollector = {
    $o = [ordered]@{}
    $cim = $null; try { $cim = New-CimSession -ErrorAction Stop } catch {}
    function Get-Q([string]$Query, [string]$Ns = 'root/cimv2') {
        try { if ($cim) { @(Get-CimInstance -CimSession $cim -Namespace $Ns -Query $Query -ErrorAction Stop) } else { @(Get-CimInstance -Namespace $Ns -Query $Query -ErrorAction Stop) } } catch { @() }
    }
    $cs = (Get-Q 'SELECT Manufacturer,Model,TotalPhysicalMemory FROM Win32_ComputerSystem') | Select-Object -First 1
    $os = (Get-Q 'SELECT Caption,OSArchitecture,InstallDate,LastBootUpTime FROM Win32_OperatingSystem') | Select-Object -First 1
    $bios = (Get-Q 'SELECT SerialNumber,SMBIOSBIOSVersion FROM Win32_BIOS') | Select-Object -First 1
    $bb = (Get-Q 'SELECT Product FROM Win32_BaseBoard') | Select-Object -First 1
    $prod = (Get-Q 'SELECT Version FROM Win32_ComputerSystemProduct') | Select-Object -First 1
    $o.PcName = $env:COMPUTERNAME
    $o.User = $env:USERNAME
    $o.Maker = ([string]$cs.Manufacturer).Trim()
    $o.Model = ([string]$cs.Model).Trim()
    # Lenovo: Model la ma may (20XX...), ten de doc nam o Win32_ComputerSystemProduct.Version
    if ($o.Maker -match 'Lenovo' -and $prod -and $prod.Version -and $prod.Version -ne $o.Model) { $o.Model = "$($prod.Version) ($($o.Model))" }
    $o.Board = ([string]$bb.Product).Trim()
    $o.Serial = ([string]$bios.SerialNumber).Trim()
    $o.Bios = ([string]$bios.SMBIOSBIOSVersion).Trim()

    $cpu = @(Get-Q 'SELECT Name,NumberOfCores,NumberOfLogicalProcessors FROM Win32_Processor')
    $o.CpuName = (([string]($cpu | Select-Object -First 1).Name) -replace '\s+', ' ' -replace '\((R|TM)\)', '').Trim()
    $o.Cores = [int](($cpu | Measure-Object NumberOfCores -Sum).Sum)
    $o.Threads = [int](($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum)

    $mods = @(Get-Q 'SELECT Capacity,SMBIOSMemoryType,ConfiguredClockSpeed,Speed FROM Win32_PhysicalMemory')
    $o.RamTotal = [long]$cs.TotalPhysicalMemory
    $o.RamInstalled = [long](($mods | Measure-Object Capacity -Sum).Sum)
    $o.RamSticks = $mods.Count
    $t = ($mods | Select-Object -First 1)
    $o.RamType = switch ([int]$t.SMBIOSMemoryType) { 20 { 'DDR' } 21 { 'DDR2' } 24 { 'DDR3' } 26 { 'DDR4' } 34 { 'DDR5' } 35 { 'LPDDR5' } 30 { 'LPDDR4' } 29 { 'LPDDR3' } default { '' } }
    $o.RamSpeed = [int]$(if ($t.ConfiguredClockSpeed) { $t.ConfiguredClockSpeed } else { $t.Speed })

    # Card do hoa: dung luong VRAM that nam trong registry (AdapterRAM cua WMI bi gioi han 4 GB)
    $vram = @{}
    try {
        foreach ($k in Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -ErrorAction Stop) {
            $p = Get-ItemProperty -LiteralPath $k.PSPath -ErrorAction SilentlyContinue
            if (-not $p -or -not $p.DriverDesc) { continue }
            $m = $p.'HardwareInformation.qwMemorySize'
            if (-not $m) { $m = $p.'HardwareInformation.MemorySize'; if ($m -is [byte[]]) { $m = [BitConverter]::ToUInt32($m, 0) } }
            if ($m) { $vram[[string]$p.DriverDesc] = [long]$m }
        }
    } catch {}
    $o.Gpus = @(Get-Q 'SELECT Name,DriverVersion,AdapterRAM FROM Win32_VideoController' | Where-Object { $_.Name -notmatch 'Microsoft Basic|Remote Display|Virtual|Parsec|Meta Virtual' } | ForEach-Object {
            $mem = if ($vram.ContainsKey([string]$_.Name)) { $vram[[string]$_.Name] } else { [long][uint32]$_.AdapterRAM }
            [pscustomobject]@{ Name = ([string]$_.Name).Trim(); Driver = [string]$_.DriverVersion; Vram = $mem }
        } | Sort-Object Vram -Descending)

    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
    $o.OsName = ([string]$os.Caption -replace '^Microsoft\s+', '').Trim()
    $o.OsVersion = $(if ($cv.DisplayVersion) { $cv.DisplayVersion } else { $cv.ReleaseId })
    $o.OsBuild = '{0}.{1}' -f $cv.CurrentBuild, $cv.UBR
    $o.OsArch = [string]$os.OSArchitecture
    $o.InstallDate = $os.InstallDate
    $o.Boot = $os.LastBootUpTime
    # Fast Startup / ngu dong / ngu: LastBootUpTime giu nguyen; lay lan thuc day gan nhat (Power-Troubleshooter, su kien 1)
    $o.Wake = $null
    try {
        $ev = Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Power-Troubleshooter'; Id = 1 } -MaxEvents 1 -ErrorAction Stop
        if ($ev -and $ev.TimeCreated -gt $o.Boot) { $o.Wake = $ev.TimeCreated }
    } catch {}
    $o.FastStartup = ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -ErrorAction SilentlyContinue).HiberbootEnabled -eq 1)

    # Mang: moi card dang co (ke ca VPN nhu Tailscale), card dang ket noi len truoc
    $o.Nets = @()
    try {
        $o.Nets = @([Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | Where-Object {
                $_.NetworkInterfaceType -notin 'Loopback', 'Tunnel' -and $_.Description -notmatch 'Wi-Fi Direct Virtual|WAN Miniport|Teredo|ISATAP|6to4|Kernel Debug|Pseudo-Interface'
            } | ForEach-Object {
                $all = @($_.GetIPProperties().UnicastAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' } | ForEach-Object { $_.Address.ToString() })
                $ip = @($all | Where-Object { $_ -notlike '169.254.*' }); if (-not $ip) { $ip = $all }
                $up = ($_.OperationalStatus -eq 'Up')
                $bps = [double]$_.Speed
                $speed = if ($bps -ge 1e9) { '{0:0.#} Gbps' -f ($bps / 1e9) } elseif ($bps -ge 1e6) { '{0:0.#} Mbps' -f ($bps / 1e6) } elseif ($bps -gt 0) { '{0:0} Kbps' -f ($bps / 1e3) } else { '' }
                $mac = (($_.GetPhysicalAddress().GetAddressBytes() | ForEach-Object { $_.ToString('X2') }) -join '-')
                [pscustomobject]@{ Name = $_.Name; Desc = $_.Description; Up = $up; Status = $(if ($up) { 'Up' } else { 'Disconnected' }); Ip = ($ip -join ', '); Speed = $speed; Mac = $mac }
            } | Sort-Object @{ e = { -not $_.Up } }, Name)
    } catch {}

    # O dia: o vat ly kem cac phan vung co ky tu o
    $o.Disks = @()
    $st = 'root/Microsoft/Windows/Storage'
    $mediaName = @{ 3 = 'HDD'; 4 = 'SSD'; 5 = 'SCM' }
    $busName = @{ 1 = 'SCSI'; 2 = 'ATAPI'; 3 = 'ATA'; 4 = '1394'; 5 = 'SSA'; 6 = 'Fibre Channel'; 7 = 'USB'; 8 = 'RAID'; 9 = 'iSCSI'; 10 = 'SAS'; 11 = 'SATA'; 12 = 'SD'; 13 = 'MMC'; 15 = 'File Backed Virtual'; 16 = 'Storage Spaces'; 17 = 'NVMe' }
    # Khi module Storage da nap, PowerShell doi MediaType / BusType / DriveLetter sang chu: nhan ca so lan chu
    $nameOf = { param($v, $map) $t = [string]$v; $n = 0; if ([int]::TryParse($t, [ref]$n)) { [string]$map[$n] } elseif ($t -eq 'Unspecified') { '' } else { $t } }
    $letterOf = { param($v) if ($null -eq $v) { return '' }; $t = [string]$v; $n = 0; if ([int]::TryParse($t, [ref]$n)) { if ($n -gt 0) { [string][char]$n } else { '' } } else { $t.Trim([char]0).Trim() } }
    $phys = @{}; foreach ($p in (Get-Q 'SELECT DeviceId,MediaType FROM MSFT_PhysicalDisk' $st)) { $phys[[string]$p.DeviceId] = & $nameOf $p.MediaType $mediaName }
    $parts = @(Get-Q 'SELECT DiskNumber,DriveLetter FROM MSFT_Partition' $st | Where-Object { & $letterOf $_.DriveLetter })
    $o.Disks = @(Get-Q 'SELECT Number,FriendlyName,Size,BusType FROM MSFT_Disk' $st | Sort-Object Number | ForEach-Object {
            $n = [int]$_.Number
            $vols = @($parts | Where-Object { [int]$_.DiskNumber -eq $n } | ForEach-Object {
                    $l = & $letterOf $_.DriveLetter
                    try {
                        $v = New-Object IO.DriveInfo "$l`:\"
                        if ($v.IsReady -and $v.TotalSize) { [pscustomobject]@{ Letter = "$l`:"; Label = [string]$v.VolumeLabel; Size = [long]$v.TotalSize; Free = [long]$v.AvailableFreeSpace } }
                    } catch {}
                } | Sort-Object Letter)
            [pscustomobject]@{ Number = $n; Name = ([string]$_.FriendlyName).Trim(); Size = [long]$_.Size; Media = $phys[[string]$n]; Bus = (& $nameOf $_.BusType $busName); Volumes = $vols }
        })
    if (-not $o.Disks) {
        # Khong doc duoc thong tin o vat ly (thieu quyen): chi liet ke phan vung
        $vols = @(Get-Q 'SELECT DeviceID,VolumeName,Size,FreeSpace FROM Win32_LogicalDisk WHERE DriveType=3' | ForEach-Object { [pscustomobject]@{ Letter = $_.DeviceID; Label = [string]$_.VolumeName; Size = [long]$_.Size; Free = [long]$_.FreeSpace } })
        if ($vols) { $o.Disks = @([pscustomobject]@{ Number = -1; Name = 'Các phân vùng'; Size = [long](($vols | Measure-Object Size -Sum).Sum); Media = ''; Bus = ''; Volumes = $vols }) }
    }
    if ($cim) { Remove-CimSession $cim -ErrorAction SilentlyContinue }
    [pscustomobject]$o
}

function Get-TWDashboardInfo {
    return @(Invoke-TWBackground -Script $script:TWDashCollector -Status 'Đang đọc thông tin máy…')[0]
}
# Ban luu lan doc truoc: mo trang Tong quan la hien ngay, roi doc lai so lieu moi o nen
function Get-TWDashCachePath { Join-Path $script:TWDataDir 'dash-cache.xml' }
function Read-TWDashCache {
    $p = Get-TWDashCachePath
    if (-not (Test-Path -LiteralPath $p)) { return $null }
    try { return (Import-Clixml -LiteralPath $p) } catch { return $null }
}
function Save-TWDashCache($Info) { try { $Info | Export-Clixml -LiteralPath (Get-TWDashCachePath) -Depth 4 } catch {} }

# Muc dung GPU: lay tu bo dem hieu nang qua WMI (ten lop khong doi theo ngon ngu Windows). Chay nen, khong chan giao dien.
$script:TWGpuCollector = {
    $res = [pscustomobject]@{ Util = -1.0; Dedicated = [long]-1; Shared = [long]-1 }
    try {
        $eng = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUEngine -ErrorAction Stop)
        $by = @{}
        foreach ($e in $eng) {
            if ($e.Name -match '_(engtype_.+)$') { $k = $Matches[1]; $by[$k] = [double]$by[$k] + [double]$e.UtilizationPercentage }
        }
        $max = 0.0; foreach ($v in $by.Values) { if ($v -gt $max) { $max = $v } }
        $res.Util = [Math]::Min(100.0, $max)
        $mem = @(Get-CimInstance Win32_PerfFormattedData_GPUPerformanceCounters_GPUAdapterMemory -ErrorAction Stop)
        $res.Dedicated = [long](($mem | Measure-Object DedicatedUsage -Sum).Sum)
        $res.Shared = [long](($mem | Measure-Object SharedUsage -Sum).Sum)
    } catch {}
    $res
}

# % CPU giong Task Manager (bo dem Processor Utility, tinh theo xung nhip thuc te);
# Windows khong co bo dem nay thi tinh tu hai lan doc GetSystemTimes.
function Get-TWCpuLoad {
    $u = [LAWindows.Procs]::CpuUtility()
    if ($u -ge 0) { $script:TWCpuPrev = $null; return $u }
    $now = [LAWindows.Procs]::SystemTimes()
    $prev = $script:TWCpuPrev
    $script:TWCpuPrev = $now
    if (-not $prev) { return -1 }
    $idle = $now[0] - $prev[0]; $total = ($now[1] - $prev[1]) + ($now[2] - $prev[2])
    if ($total -le 0) { return -1 }
    return [Math]::Max(0.0, [Math]::Min(100.0, 100.0 * (1 - $idle / $total)))
}

# Trang tai driver cua hang theo so serial (Dell, Lenovo), cac hang khac tim theo model.
function Get-TWDriverSupportUrl([string]$Maker, [string]$Model, [string]$Serial) {
    $m = "$Maker".ToLowerInvariant()
    $sn = "$Serial".Trim()
    $okSerial = $sn.Length -ge 4 -and $sn -notmatch '^(to be filled|default string|system serial|none|n/?a|0+|1234567890)'
    $q = { param($t) 'https://www.google.com/search?q=' + [uri]::EscapeDataString($t) }
    if ($okSerial -and $m -match 'dell') { return "https://www.dell.com/support/home/product-support/servicetag/$([uri]::EscapeDataString($sn))/drivers" }
    if ($okSerial -and $m -match 'lenovo') { return "https://pcsupport.lenovo.com/search?query=$([uri]::EscapeDataString($sn))" }
    $model = ("$Model" -replace '\(.*\)', '').Trim()
    if ($m -match 'hp|hewlett') { return (& $q "$model driver site:support.hp.com") }
    if ($m -match 'asus') { return (& $q "$model driver site:asus.com") }
    if ($m -match 'acer') { return (& $q "$model driver site:acer.com") }
    if ($m -match 'msi|micro-star') { return (& $q "$model driver site:msi.com") }
    if ($m -match 'gigabyte') { return (& $q "$model driver site:gigabyte.com") }
    if ($m -match 'dell') { return (& $q "Dell $model driver") }
    if ($m -match 'lenovo') { return (& $q "Lenovo $model driver") }
    return (& $q "$Maker $model driver".Trim())
}
