# Thiet lap: dinh danh may, tai khoan, ca nhan hoa, pin & nguon, kich hoat ban quyen (Windows / Office / phan mem khac)
# Chi dung cong cu co san cua Windows (CIM, slmgr.vbs, ospp.vbs, powercfg, LocalAccounts).

$script:TWWinAppId = '55c92734-d682-4d71-983e-d6ec3f16059f'
$script:TWOfficeAppId = '0ff1ce15-a989-479d-af46-f275c6370663'

# ---------------- Kich hoat ----------------
function Get-TWLicenseStatusText([int]$Status, [long]$GraceMinutes) {
    $days = [Math]::Floor($GraceMinutes / 1440)
    switch ($Status) {
        1 {
            if ($GraceMinutes -le 0) { return @('Đã kích hoạt vĩnh viễn', 'Tốt') }
            return @("Đã kích hoạt – còn $days ngày, Windows tự gia hạn", 'Tốt')
        }
        0 { return @('Chưa kích hoạt', 'Cần sửa') }
        2 { return @("Chưa kích hoạt – đang dùng thử, còn $days ngày", 'Nên xem') }
        3 { return @("Cần kích hoạt lại (đổi phần cứng) – còn $days ngày", 'Nên xem') }
        4 { return @("Bản quyền không hợp lệ – còn $days ngày", 'Cần sửa') }
        5 { return @('Chưa kích hoạt (đang hiện thông báo)', 'Cần sửa') }
        6 { return @("Đang dùng thử mở rộng – còn $days ngày", 'Nên xem') }
        default { return @("Không rõ ($Status)", 'Thông tin') }
    }
}
function Get-TWChannelText([string]$Channel, [string]$Description) {
    $c = "$Channel $Description"
    if ($c -match 'KMSCLIENT|KMS') { return 'Volume KMS (máy chủ KMS, 180 ngày tự gia hạn)' }
    if ($c -match 'MAK') { return 'Volume MAK (key doanh nghiệp)' }
    if ($c -match 'OEM') { return 'OEM (key theo máy)' }
    if ($c -match 'Retail') { return 'Retail (key bán lẻ)' }
    if ($c -match 'Subscription|Sub') { return 'Thuê bao' }
    return $Channel
}
# Moi san pham dung co che cap phep cua Windows (Windows, Office MSI/Volume, Visio, Project) co key
function Get-TWSppProducts {
    $out = New-Object System.Collections.Generic.List[object]
    try {
        $ps = @(Get-CimInstance SoftwareLicensingProduct -Filter 'PartialProductKey IS NOT NULL' -ErrorAction Stop)
    } catch { Write-TWLog "Không đọc được thông tin bản quyền: $($_.Exception.Message)" 'WARN'; return @() }
    foreach ($p in $ps) {
        $kind = if ($p.ApplicationID -eq $script:TWWinAppId) { 'Windows' } elseif ($p.ApplicationID -eq $script:TWOfficeAppId) { 'Office' } else { 'Khác' }
        $st = Get-TWLicenseStatusText ([int]$p.LicenseStatus) ([long]$p.GracePeriodRemaining)
        $kms = @($p.KeyManagementServiceMachine, $p.DiscoveredKeyManagementServiceMachineName) | Where-Object { $_ } | Select-Object -First 1
        $name = [string]$p.Name
        if ($kind -eq 'Office' -and $p.LicenseFamily) { $name = "Office – $($p.LicenseFamily)" }
        $out.Add([pscustomobject]@{
            Kind = $kind; Name = $name; Family = [string]$p.LicenseFamily; Status = [int]$p.LicenseStatus; StatusText = $st[0]; Level = $st[1]
            Channel = Get-TWChannelText ([string]$p.ProductKeyChannel) ([string]$p.Description); PartialKey = [string]$p.PartialProductKey
            Kms = [string]$kms; GraceDays = [Math]::Floor([long]$p.GracePeriodRemaining / 1440); Id = [string]$p.ID
        })
    }
    return $out.ToArray()
}
# Office Click-to-Run (Microsoft 365 / 2016-2024 ban le) – thue bao dang nhap tai khoan khong nam trong SoftwareLicensingProduct
function Get-TWOfficeInstall {
    $c = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' -ErrorAction SilentlyContinue
    $o = [pscustomobject]@{ ClickToRun = [bool]$c; Products = @(); Version = ''; Subscription = $false; OsppPath = '' }
    if ($c) {
        $o.Products = @(([string]$c.ProductReleaseIds) -split ',' | Where-Object { $_ })
        $o.Version = [string]$c.VersionToReport
    }
    $lic = Join-Path $env:LOCALAPPDATA 'Microsoft\Office\Licenses'
    if (Test-Path -LiteralPath $lic) { $o.Subscription = [bool](Get-ChildItem -LiteralPath $lic -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1) }
    foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)})) {
        if (-not $root) { continue }
        foreach ($v in 'Office16', 'Office15') {
            $f = Join-Path $root "Microsoft Office\$v\OSPP.VBS"
            if (Test-Path -LiteralPath $f) { $o.OsppPath = $f; break }
        }
        if ($o.OsppPath) { break }
    }
    return $o
}
function Get-TWLicenseService {
    $s = $null; try { $s = Get-CimInstance SoftwareLicensingService -ErrorAction Stop } catch {}
    $bios = if ($s) { [string]$s.OA3xOriginalProductKey } else { '' }
    return [pscustomobject]@{
        BiosKey = $bios                                           # chi dung noi bo, khong hien day du
        BiosKeyMasked = $(if ($bios.Length -ge 5) { '…' + $bios.Substring($bios.Length - 5) } else { '' })
        BiosKeyDesc = $(if ($s) { [string]$s.OA3xOriginalProductKeyDescription } else { '' })
        RearmCount = $(if ($s) { [int]$s.RemainingWindowsReArmCount } else { -1 })
        Kms = $(if ($s) { [string]$s.KeyManagementServiceMachine } else { '' })
    }
}
# Phan mem thuong mai can ban quyen rieng (doi chieu ten trong danh sach phan mem da cai)
$script:TWCommercialPatterns = @(
    'Adobe (Acrobat(?! Reader)|Photoshop|Illustrator|Premiere|After Effects|InDesign|Lightroom|Audition|Animate)', 'Autodesk|AutoCAD|Revit|3ds Max|Maya',
    'SketchUp', 'CorelDRAW|Corel ', 'Microsoft (Visio|Project)', 'WinRAR', 'Internet Download Manager', 'Foxit (PDF Editor|PhantomPDF)',
    'VMware Workstation', 'Kaspersky|ESET|Bitdefender|Norton|McAfee|Avast Premium|BKAV Pro|Trend Micro', 'MISA|FAST Accounting|Bravo',
    'SolidWorks|CATIA|ETABS|SAP2000|MATLAB', 'Camtasia|Snagit', 'Nitro (Pro|PDF)', 'ABBYY FineReader', 'Wondershare', 'TeamViewer', 'UltraViewer', 'AnyDesk'
)
function Get-TWCommercialApps {
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    $rx = '(' + ($script:TWCommercialPatterns -join ')|(') + ')'
    $seen = @{}
    $list = foreach ($e in (Get-ItemProperty $keys -ErrorAction SilentlyContinue)) {
        $n = [string]$e.DisplayName
        if (-not $n -or $e.SystemComponent -eq 1 -or $n -notmatch $rx -or $seen[$n]) { continue }
        $seen[$n] = $true
        [pscustomobject]@{ Name = $n; Publisher = [string]$e.Publisher; Version = [string]$e.DisplayVersion }
    }
    return @($list | Sort-Object Name)
}
# Phan mem diet virus dang ky voi Windows Security Center
function Get-TWAntivirus {
    $out = foreach ($a in @(Get-CimInstance -Namespace root\SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue)) {
        $st = [int]$a.productState
        $on = ((($st -shr 12) -band 0xF) -eq 1)
        $fresh = ((($st -shr 4) -band 0xF) -eq 0)
        [pscustomobject]@{ Name = [string]$a.displayName; On = $on; UpToDate = $fresh
            Text = $(if ($on) { 'Đang bật' } else { 'Đang tắt' }) + $(if ($fresh) { ', dữ liệu mới' } else { ', dữ liệu cũ – cần cập nhật' }) }
    }
    return @($out)
}
function Test-TWProductKey([string]$Key) { return ($Key.Trim().ToUpperInvariant() -match '^([A-Z0-9]{5}-){4}[A-Z0-9]{5}$') }
function Invoke-TWScriptHost([string]$Vbs, [string[]]$Arguments) {
    $cs = Join-Path $env:WINDIR 'System32\cscript.exe'
    $out = & $cs //nologo $Vbs @Arguments 2>&1 | Out-String
    return $out.Trim()
}
function Invoke-TWSlmgr([string[]]$Arguments) {
    $r = Invoke-TWScriptHost (Join-Path $env:WINDIR 'System32\slmgr.vbs') $Arguments
    Write-TWLog "slmgr $($Arguments[0]): $r"
    return $r
}
function Install-TWWindowsKey([string]$Key) {
    $k = $Key.Trim().ToUpperInvariant()
    if (-not (Test-TWProductKey $k)) { throw 'Key không đúng dạng XXXXX-XXXXX-XXXXX-XXXXX-XXXXX.' }
    $a = Invoke-TWSlmgr @('/ipk', $k)
    if ($a -match '0x[0-9A-F]{8}') { throw "Windows không nhận key: $a" }
    return (Invoke-TWSlmgr @('/ato'))
}
function Invoke-TWOfficeActivate([string]$OsppPath, [string]$Key = '') {
    if (-not $OsppPath) { throw 'Không tìm thấy OSPP.VBS (Office bản thuê bao Microsoft 365 kích hoạt bằng cách đăng nhập tài khoản trong Word/Excel).' }
    if ($Key) {
        $k = $Key.Trim().ToUpperInvariant()
        if (-not (Test-TWProductKey $k)) { throw 'Key không đúng dạng XXXXX-XXXXX-XXXXX-XXXXX-XXXXX.' }
        $r = Invoke-TWScriptHost $OsppPath @("/inpkey:$k"); Write-TWLog "ospp inpkey: $r"
    }
    $r = Invoke-TWScriptHost $OsppPath @('/act'); Write-TWLog "ospp act: $r"
    return $r
}

# ---------------- Dinh danh ----------------
function Get-TWIdentity {
    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $nt = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
    $pending = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName' -ErrorAction SilentlyContinue).ComputerName
    return [pscustomobject]@{
        Name = $env:COMPUTERNAME; PendingName = $(if ($pending -and $pending -ne $env:COMPUTERNAME) { $pending } else { '' })
        Description = [string]$os.Description; PartOfDomain = [bool]$cs.PartOfDomain
        Workgroup = $(if ($cs.PartOfDomain) { [string]$cs.Domain } else { [string]$cs.Workgroup })
        Owner = [string]$nt.RegisteredOwner; Organization = [string]$nt.RegisteredOrganization
    }
}
# Ten NetBIOS: 1-15 ky tu, chu/so/gach ngang, khong toan so, khong bat dau/ket thuc bang gach
function Test-TWComputerName([string]$Name) {
    return ($Name -match '^[A-Za-z0-9](?:[A-Za-z0-9-]{0,13}[A-Za-z0-9])?$' -and $Name -notmatch '^\d+$')
}
function Set-TWIdentity([string]$Name, [string]$Description, [string]$Workgroup, [string]$Owner, [string]$Organization) {
    $cur = Get-TWIdentity; $restart = $false
    if ($Name -and $Name -ne $cur.Name -and $Name -ne $cur.PendingName) {
        if (-not (Test-TWComputerName $Name)) { throw 'Tên máy chỉ gồm chữ không dấu, số và dấu gạch ngang, tối đa 15 ký tự.' }
        Rename-Computer -NewName $Name -Force -ErrorAction Stop -WarningAction SilentlyContinue
        Write-TWLog "Đổi tên máy thành $Name (cần khởi động lại)" 'OK'; $restart = $true
    }
    if ($Description -ne $cur.Description) {
        Get-CimInstance Win32_OperatingSystem | Set-CimInstance -Property @{ Description = $Description } -ErrorAction Stop
        Write-TWLog "Đổi mô tả máy: $Description" 'OK'
    }
    if ($Workgroup -and -not $cur.PartOfDomain -and $Workgroup -ne $cur.Workgroup) {
        if ($Workgroup -notmatch '^[A-Za-z0-9_-]{1,15}$') { throw 'Tên Workgroup chỉ gồm chữ không dấu, số, gạch, tối đa 15 ký tự.' }
        Add-Computer -WorkgroupName $Workgroup -ErrorAction Stop -WarningAction SilentlyContinue
        Write-TWLog "Đổi Workgroup thành $Workgroup (cần khởi động lại)" 'OK'; $restart = $true
    }
    $nt = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    if ($Owner -ne $cur.Owner) { Set-ItemProperty -Path $nt -Name RegisteredOwner -Value $Owner -ErrorAction Stop }
    if ($Organization -ne $cur.Organization) { Set-ItemProperty -Path $nt -Name RegisteredOrganization -Value $Organization -ErrorAction Stop }
    return $restart
}

# ---------------- Tai khoan ----------------
function Get-TWLocalAccounts {
    $admins = @{}
    try { foreach ($m in @(Get-LocalGroupMember -SID 'S-1-5-32-544' -ErrorAction Stop)) { $admins[[string]$m.SID] = $true } }
    catch {
        # Get-LocalGroupMember loi khi nhom co SID mo coi: doc bang ADSI
        try {
            $g = [ADSI]"WinNT://$env:COMPUTERNAME/$((New-Object Security.Principal.SecurityIdentifier 'S-1-5-32-544').Translate([Security.Principal.NTAccount]).Value.Split('\')[-1]),group"
            foreach ($m in @($g.Invoke('Members'))) { $sid = New-Object Security.Principal.SecurityIdentifier ($m.GetType().InvokeMember('objectSid', 'GetProperty', $null, $m, $null)), 0; $admins[$sid.Value] = $true }
        } catch {}
    }
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    # Bo tai khoan he thong an (DefaultAccount 503, WDAGUtilityAccount 504)
    return @(Get-LocalUser -ErrorAction SilentlyContinue | Where-Object { [string]$_.SID -notmatch '-(503|504)$' } | ForEach-Object {
        $sid = [string]$_.SID
        [pscustomobject]@{
            Name = $_.Name; FullName = [string]$_.FullName; Enabled = [bool]$_.Enabled; IsAdmin = [bool]$admins[$sid]
            IsMe = ($sid -eq $me); BuiltIn = ($sid -match '-(500|501|503|504)$'); Sid = $sid
            HasPassword = [bool]$_.PasswordRequired -or [bool]$_.PasswordLastSet
            LastLogon = $_.LastLogon; Description = [string]$_.Description
        }
    })
}
function Get-TWAdminGroupName { return (New-Object Security.Principal.SecurityIdentifier 'S-1-5-32-544').Translate([Security.Principal.NTAccount]).Value.Split('\')[-1] }
function Get-TWUsersGroupName { return (New-Object Security.Principal.SecurityIdentifier 'S-1-5-32-545').Translate([Security.Principal.NTAccount]).Value.Split('\')[-1] }
function Test-TWUserName([string]$Name) { return ($Name -and $Name.Length -le 20 -and $Name -notmatch '["/\\\[\]:;|=,+*?<>@]' -and $Name.Trim() -eq $Name -and $Name -notmatch '^\.+$') }
function New-TWLocalAccount([string]$Name, [Security.SecureString]$Password, [bool]$Admin) {
    if (-not (Test-TWUserName $Name)) { throw 'Tên tài khoản tối đa 20 ký tự, không chứa " / \ [ ] : ; | = , + * ? < > @.' }
    if ($Password -and $Password.Length -gt 0) { New-LocalUser -Name $Name -Password $Password -PasswordNeverExpires -ErrorAction Stop | Out-Null }
    else { New-LocalUser -Name $Name -NoPassword -ErrorAction Stop | Out-Null; Set-LocalUser -Name $Name -PasswordNeverExpires $true -ErrorAction SilentlyContinue }
    Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $Name -ErrorAction SilentlyContinue
    if ($Admin) { Add-LocalGroupMember -SID 'S-1-5-32-544' -Member $Name -ErrorAction Stop }
    Write-TWLog "Đã tạo tài khoản $Name$(if ($Admin) { ' (Administrator)' })" 'OK'
}
function Set-TWAccountAdmin($Account, [bool]$Admin) {
    if ($Admin) { Add-LocalGroupMember -SID 'S-1-5-32-544' -Member $Account.Name -ErrorAction Stop; Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $Account.Name -ErrorAction SilentlyContinue }
    else {
        $others = @(Get-TWLocalAccounts | Where-Object { $_.IsAdmin -and $_.Enabled -and $_.Sid -ne $Account.Sid })
        if (-not $others) { throw 'Đây là tài khoản Administrator duy nhất đang bật – không thể bỏ quyền.' }
        Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $Account.Name -ErrorAction SilentlyContinue
        Remove-LocalGroupMember -SID 'S-1-5-32-544' -Member $Account.Name -ErrorAction Stop
    }
    Write-TWLog "$($Account.Name): $(if ($Admin) { 'cấp' } else { 'bỏ' }) quyền Administrator" 'OK'
}
function Set-TWAccountEnabled($Account, [bool]$Enabled) {
    if (-not $Enabled -and $Account.IsMe) { throw 'Không thể khóa tài khoản đang đăng nhập.' }
    if ($Enabled) { Enable-LocalUser -SID $Account.Sid -ErrorAction Stop } else { Disable-LocalUser -SID $Account.Sid -ErrorAction Stop }
    Write-TWLog "$($Account.Name): $(if ($Enabled) { 'mở khóa' } else { 'khóa' })" 'OK'
}
function Remove-TWLocalAccount($Account) {
    if ($Account.IsMe) { throw 'Không thể xóa tài khoản đang đăng nhập.' }
    if ($Account.BuiltIn) { throw 'Không xóa tài khoản có sẵn của Windows – chỉ khóa được.' }
    Remove-LocalUser -SID $Account.Sid -ErrorAction Stop
    Write-TWLog "Đã xóa tài khoản $($Account.Name) (thư mục C:\Users\$($Account.Name) được giữ lại)" 'OK'
}
function Set-TWAccountPassword($Account, [Security.SecureString]$Password) {
    Set-LocalUser -SID $Account.Sid -Password $Password -ErrorAction Stop
    Write-TWLog "$($Account.Name): đã đặt mật khẩu mới" 'OK'
}

# ---------------- Ca nhan hoa ----------------
$script:TWPersonalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$script:TWExplorerAdv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
$script:TWDesktopIconKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'
$script:TWDesktopIcons = [ordered]@{
    ThisPC = '{20D04FE0-3AEA-1069-A2D8-08002B30309D}'; UserFiles = '{59031a47-3f72-44a7-89c5-5595fe6b30ee}'
    Network = '{F02C1A0D-BE21-4350-88B0-7367FC96EF3C}'; Recycle = '{645FF040-5081-101B-9F08-00AA002F954E}'; Control = '{5399E694-6CE5-4D6C-8FCE-1D8870FDCBA0}'
}
function Get-TWPersonalization {
    $p = Get-ItemProperty $script:TWPersonalize -ErrorAction SilentlyContinue
    $a = Get-ItemProperty $script:TWExplorerAdv -ErrorAction SilentlyContinue
    $d = Get-ItemProperty $script:TWDesktopIconKey -ErrorAction SilentlyContinue
    $o = [ordered]@{
        WinLight = ($p.SystemUsesLightTheme -ne 0); AppsLight = ($p.AppsUseLightTheme -ne 0); Transparency = ($p.EnableTransparency -ne 0)
        ShowHidden = ($a.Hidden -eq 1); ShowExt = ($a.HideFileExt -eq 0)
    }
    foreach ($k in $script:TWDesktopIcons.Keys) {
        $v = $d.($script:TWDesktopIcons[$k])
        # Mac dinh: chi hien Thung rac
        $o["Icon$k"] = if ($null -eq $v) { $k -eq 'Recycle' } else { $v -eq 0 }
    }
    return [pscustomobject]$o
}
# Tra ve $true neu can khoi dong lai Explorer
function Set-TWPersonalization($Want) {
    $cur = Get-TWPersonalization; $explorer = $false
    $map = @{ WinLight = @($script:TWPersonalize, 'SystemUsesLightTheme'); AppsLight = @($script:TWPersonalize, 'AppsUseLightTheme'); Transparency = @($script:TWPersonalize, 'EnableTransparency') }
    foreach ($k in $map.Keys) {
        if ($Want.$k -ne $cur.$k) { Set-TWRegValue $map[$k][0] $map[$k][1] ([int][bool]$Want.$k) 'DWord' }
    }
    if ($Want.ShowHidden -ne $cur.ShowHidden) { Set-TWRegValue $script:TWExplorerAdv 'Hidden' $(if ($Want.ShowHidden) { 1 } else { 2 }) 'DWord'; $explorer = $true }
    if ($Want.ShowExt -ne $cur.ShowExt) { Set-TWRegValue $script:TWExplorerAdv 'HideFileExt' $(if ($Want.ShowExt) { 0 } else { 1 }) 'DWord'; $explorer = $true }
    foreach ($k in $script:TWDesktopIcons.Keys) {
        if ($Want."Icon$k" -ne $cur."Icon$k") { Set-TWRegValue $script:TWDesktopIconKey $script:TWDesktopIcons[$k] $(if ($Want."Icon$k") { 0 } else { 1 }) 'DWord'; $explorer = $true }
    }
    Write-TWLog 'Đã lưu cá nhân hóa' 'OK'
    return $explorer
}

# ---------------- Pin & nguon ----------------
function Get-TWBatteryInfo {
    $b = @(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)[0]
    if (-not $b) { return $null }
    $design = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction SilentlyContinue)[0].DesignedCapacity
    $full = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue)[0].FullChargedCapacity
    $health = if ($design -gt 0 -and $full -gt 0) { [Math]::Min(100, [Math]::Round(100.0 * $full / $design)) } else { -1 }
    $charging = $b.BatteryStatus -in 2, 6, 7, 8, 9
    return [pscustomobject]@{ Name = [string]$b.Name; Percent = [int]$b.EstimatedChargeRemaining; Charging = $charging; Plugged = ($b.BatteryStatus -ne 1)
        Design = $design; Full = $full; Health = $health; Minutes = $(if ($b.EstimatedRunTime -and $b.EstimatedRunTime -lt 71582788) { [int]$b.EstimatedRunTime } else { -1 }) }
}
# Gia tri hien tai (giay / chi so) cua mot thiet lap nguon: lay 2 so 0x... cuoi (AC, DC) – khong phu thuoc ngon ngu
function ConvertFrom-TWPowerQuery([string[]]$Lines) {
    $hex = @($Lines | ForEach-Object { [regex]::Matches($_, ':\s*0x([0-9a-fA-F]{8})\s*$') } | ForEach-Object { [Convert]::ToInt64($_.Groups[1].Value, 16) })
    if ($hex.Count -lt 2) { return $null }
    return [pscustomobject]@{ AC = $hex[-2]; DC = $hex[-1] }
}
function Get-TWPowerSetting([string]$Sub, [string]$Setting) { return (ConvertFrom-TWPowerQuery @(& powercfg.exe /q SCHEME_CURRENT $Sub $Setting 2>$null)) }
function Get-TWPowerOptions {
    $pw = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' -ErrorAction SilentlyContinue
    $sm = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -ErrorAction SilentlyContinue
    return [pscustomobject]@{
        Hibernate = $(if ($null -ne $pw.HibernateEnabled) { $pw.HibernateEnabled -eq 1 } else { $pw.HibernateEnabledDefault -eq 1 }); FastStartup = ($sm.HiberbootEnabled -eq 1)
        Monitor = Get-TWPowerSetting 'SUB_VIDEO' 'VIDEOIDLE'; Sleep = Get-TWPowerSetting 'SUB_SLEEP' 'STANDBYIDLE'; Lid = Get-TWPowerSetting 'SUB_BUTTONS' 'LIDACTION'
    }
}
function Set-TWHibernate([bool]$On) {
    $o = & powercfg.exe /hibernate $(if ($On) { 'on' } else { 'off' }) 2>&1
    if ($LASTEXITCODE -ne 0) { throw "powercfg: $o" }
    Write-TWLog "Ngủ đông: $(if ($On) { 'bật' } else { 'tắt' })" 'OK'
}
function Set-TWFastStartup([bool]$On) {
    if ($On -and -not (Get-TWPowerOptions).Hibernate) { Set-TWHibernate $true }
    Set-TWRegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled' ([int]$On) 'DWord'
    Write-TWLog "Fast Startup: $(if ($On) { 'bật' } else { 'tắt' })" 'OK'
}
# Phut (0 = khong bao gio) cho man hinh / ngu; Lid: 0 khong lam gi, 1 ngu, 2 ngu dong, 3 tat may
function Set-TWPowerTimeouts([int]$MonitorAc, [int]$SleepAc, [int]$MonitorDc = -1, [int]$SleepDc = -1, [int]$LidAc = -1, [int]$LidDc = -1) {
    & powercfg.exe /change monitor-timeout-ac $MonitorAc | Out-Null
    & powercfg.exe /change standby-timeout-ac $SleepAc | Out-Null
    if ($MonitorDc -ge 0) { & powercfg.exe /change monitor-timeout-dc $MonitorDc | Out-Null }
    if ($SleepDc -ge 0) { & powercfg.exe /change standby-timeout-dc $SleepDc | Out-Null }
    if ($LidAc -ge 0) { & powercfg.exe /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION $LidAc | Out-Null }
    if ($LidDc -ge 0) { & powercfg.exe /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION $LidDc | Out-Null }
    & powercfg.exe /setactive SCHEME_CURRENT | Out-Null
    Write-TWLog "Đã đặt thời gian tắt màn hình / ngủ" 'OK'
}
function New-TWBatteryReport {
    $f = Join-Path $env:TEMP 'LAWindows-battery-report.html'
    $o = & powercfg.exe /batteryreport /output "$f" 2>&1
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $f)) { throw "Không tạo được báo cáo pin: $o" }
    return $f
}
