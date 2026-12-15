# LAWindows - Dashboard: thong tin phan cung, he dieu hanh, mang, o dia (chi doc) va muc dung CPU / RAM / GPU.

# Doc thong tin tinh (chay o runspace nen: WMI mat 1-3 giay tren may yeu).
$script:TWDashCollector = {
    $o = [ordered]@{}
    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $bios = Get-CimInstance Win32_BIOS -ErrorAction SilentlyContinue
    $bb = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue
    $prod = Get-CimInstance Win32_ComputerSystemProduct -ErrorAction SilentlyContinue
    $o.PcName = $env:COMPUTERNAME
    $o.User = $env:USERNAME
    $o.Maker = ([string]$cs.Manufacturer).Trim()
    $o.Model = ([string]$cs.Model).Trim()
    # Lenovo: Model la ma may (20XX...), ten de doc nam o Win32_ComputerSystemProduct.Version
    if ($o.Maker -match 'Lenovo' -and $prod -and $prod.Version -and $prod.Version -ne $o.Model) { $o.Model = "$($prod.Version) ($($o.Model))" }
    $o.Board = ([string]$bb.Product).Trim()
    $o.Serial = ([string]$bios.SerialNumber).Trim()
    $o.Bios = ([string]$bios.SMBIOSBIOSVersion).Trim()

    $cpu = @(Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue)
    $o.CpuName = (([string]($cpu | Select-Object -First 1).Name) -replace '\s+', ' ' -replace '\((R|TM)\)', '').Trim()
    $o.Cores = [int](($cpu | Measure-Object NumberOfCores -Sum).Sum)
    $o.Threads = [int](($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum)

    $mods = @(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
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
    $o.Gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'Microsoft Basic|Remote Display|Virtual|Parsec|Meta Virtual' } | ForEach-Object {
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
        $ips = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction Stop)
        $o.Nets = @(Get-NetAdapter -ErrorAction Stop | Where-Object { $_.Status -ne 'Not Present' } | ForEach-Object {
                $idx = $_.ifIndex
                $ip = @($ips | Where-Object { $_.InterfaceIndex -eq $idx -and $_.IPAddress -notlike '169.254.*' } | ForEach-Object { $_.IPAddress })
                if (-not $ip) { $ip = @($ips | Where-Object { $_.InterfaceIndex -eq $idx } | ForEach-Object { $_.IPAddress }) }
                [pscustomobject]@{ Name = $_.Name; Desc = $_.InterfaceDescription; Up = ($_.Status -eq 'Up'); Status = [string]$_.Status; Ip = ($ip -join ', '); Speed = [string]$_.LinkSpeed; Mac = [string]$_.MacAddress }
            } | Sort-Object @{ e = { -not $_.Up } }, Name)
    } catch {}

    # O dia: o vat ly kem cac phan vung co ky tu o
    $o.Disks = @()
    try {
        $phys = @{}; foreach ($p in @(Get-PhysicalDisk -ErrorAction SilentlyContinue)) { $phys[[string]$p.DeviceId] = [string]$p.MediaType }
        $parts = @(Get-Partition -ErrorAction Stop | Where-Object { $_.DriveLetter -and [int][char]$_.DriveLetter -gt 0 })
        $o.Disks = @(Get-Disk -ErrorAction Stop | Sort-Object Number | ForEach-Object {
                $n = $_.Number
                $vols = @($parts | Where-Object { $_.DiskNumber -eq $n } | ForEach-Object {
                        $v = Get-Volume -DriveLetter $_.DriveLetter -ErrorAction SilentlyContinue
                        if ($v -and $v.Size) { [pscustomobject]@{ Letter = "$($_.DriveLetter):"; Label = [string]$v.FileSystemLabel; Size = [long]$v.Size; Free = [long]$v.SizeRemaining } }
                    } | Sort-Object Letter)
                [pscustomobject]@{ Number = $n; Name = ([string]$_.FriendlyName).Trim(); Size = [long]$_.Size; Media = $phys[[string]$n]; Bus = [string]$_.BusType; Volumes = $vols }
            })
    } catch {}
    if (-not $o.Disks) {
        # Khong doc duoc thong tin o vat ly (thieu quyen): chi liet ke phan vung
        $vols = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction SilentlyContinue | ForEach-Object { [pscustomobject]@{ Letter = $_.DeviceID; Label = [string]$_.VolumeName; Size = [long]$_.Size; Free = [long]$_.FreeSpace } })
        if ($vols) { $o.Disks = @([pscustomobject]@{ Number = -1; Name = 'Các phân vùng'; Size = [long](($vols | Measure-Object Size -Sum).Sum); Media = ''; Bus = ''; Volumes = $vols }) }
    }
    [pscustomobject]$o
}

function Get-TWDashboardInfo {
    return @(Invoke-TWBackground -Script $script:TWDashCollector -Status 'Đang đọc thông tin máy…')[0]
}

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
