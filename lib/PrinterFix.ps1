# LAWindows - May in & chia se qua mang LAN: kiem tra va sua cac loi hay gap (0x0000011b, 0x00000709, 0x00000bc4...).
# Moi muc sua dung chung co che luu gia tri goc / hoan tac cua Tweaks.ps1. Muc nao ha bao mat co ghi chu 'risk'.

$script:TWPrintFixFile = 'data\printfix.json'
$script:TWFwGroups = @('@FirewallAPI.dll,-28502', '@FirewallAPI.dll,-32752')   # File and Printer Sharing, Network Discovery
$script:TWRoleText = @{ host = 'Máy cắm máy in'; client = 'Máy in qua mạng'; both = 'Cả hai' }

function Get-TWPrintFixData {
    $d = Import-TWJson $script:TWPrintFixFile
    $build = Get-TWWindowsBuild
    $fixes = @($d.fixes | Where-Object { (-not $_.minBuild -or $build -ge [int]$_.minBuild) })
    return [pscustomobject]@{ Fixes = $fixes; Errors = @($d.errors) }
}

# Chuan hoa ma loi nguoi dung go: '11b', '0x11B', '0x8007011b' -> '0x0000011b'
function ConvertTo-TWErrorCode([string]$Text) {
    $t = ([string]$Text).Trim().ToLowerInvariant()
    if ($t -match '^\d{9,}$') { return $t }   # vd 3227320323
    $t = $t -replace '^0x', ''
    if ($t -notmatch '^[0-9a-f]{1,8}$') { return $null }
    $v = [Convert]::ToUInt32($t, 16)
    # HRESULT_FROM_WIN32 (0x8007xxxx) -> ma Win32; rieng 0x80070035 giu nguyen vi Windows hien dung dang nay
    if (($v -shr 16) -eq 0x8007 -and ($v -band 0xFFFF) -ne 0x35) { $v = $v -band 0xFFFF }
    return ('0x{0:x8}' -f $v)
}

function Find-TWPrintError([string]$Code, $Data) {
    $c = ConvertTo-TWErrorCode $Code
    if (-not $c) { return $null }
    return $Data.Errors | Where-Object { $_.code -eq $c } | Select-Object -First 1
}

# ---------- Mang Private ----------
function Get-TWActiveNetProfiles {
    @(Get-NetConnectionProfile -ErrorAction SilentlyContinue | Where-Object { [string]$_.IPv4Connectivity -in 'LocalNetwork', 'Internet' -or [string]$_.IPv6Connectivity -in 'LocalNetwork', 'Internet' })
}

# ---------- Tuong lua ----------
function Get-TWSharingFirewallRules {
    foreach ($g in $script:TWFwGroups) {
        Get-NetFirewallRule -Group $g -ErrorAction SilentlyContinue | Where-Object { [string]$_.Profile -match 'Private|Any' }
    }
}

# ---------- Trang thai ----------
# Tra ve: Ok (true/false), Text (hien trang), ByUs (LAWindows da sua -> hoan tac duoc)
# $Pre: @{ Net; Fw; State } doc san (Get-TWPrintFixProbe) khi kiem tra ca danh sach
function Get-TWPrintFixProbe {
    $r = @(Invoke-TWBackground -Status 'Đang kiểm tra máy in và mạng LAN…' -Arguments @(, $script:TWFwGroups) -Functions 'Get-TWActiveNetProfiles', 'Get-TWSharingFirewallRules' -Script {
        $script:TWFwGroups = $args[0]
        [pscustomobject]@{ Net = @(Get-TWActiveNetProfiles | Select-Object InterfaceAlias, NetworkCategory); Fw = @(Get-TWSharingFirewallRules | ForEach-Object { [pscustomobject]@{ Enabled = [string]$_.Enabled } }) }
    }) | Select-Object -Last 1
    if (-not $r) { return $null }
    return @{ Net = $r.Net; Fw = $r.Fw; State = (Read-TWState) }
}
function Get-TWPrintFixStatus($Fix, $Pre = $null) {
    $state = if ($Pre) { $Pre.State } else { Read-TWState }
    switch ($Fix.handler) {
        'NetworkPrivate' {
            $p = if ($Pre) { $Pre.Net } else { Get-TWActiveNetProfiles }
            if (-not $p) { return [pscustomobject]@{ Ok = $false; Text = 'Chưa kết nối mạng'; ByUs = $false } }
            $pub = @($p | Where-Object { [string]$_.NetworkCategory -eq 'Public' })
            $txt = ($p | ForEach-Object { "$($_.InterfaceAlias): $(if ([string]$_.NetworkCategory -eq 'Public') { 'Public' } elseif ([string]$_.NetworkCategory -eq 'DomainAuthenticated') { 'Domain' } else { 'Private' })" }) -join ', '
            $byUs = @($state.Keys | Where-Object { $_ -like 'net|*' }).Count -gt 0
            return [pscustomobject]@{ Ok = ($pub.Count -eq 0); Text = $txt; ByUs = $byUs }
        }
        'FirewallSharing' {
            $r = if ($Pre) { @($Pre.Fw) } else { @(Get-TWSharingFirewallRules) }
            if (-not $r) { return [pscustomobject]@{ Ok = $false; Text = 'Không đọc được tường lửa'; ByUs = $false } }
            $on = @($r | Where-Object { [string]$_.Enabled -eq 'True' }).Count
            return [pscustomobject]@{ Ok = ($on -eq $r.Count); Text = "$on/$($r.Count) quy tắc đang bật"; ByUs = $state.ContainsKey('fw|enabled') }
        }
    }
    # Dich vu: dat khi dang chay va khong bi tat; registry: dat khi gia tri dung nhu muc sua
    $ok = $true
    $parts = @()
    foreach ($s in @($Fix.services)) {
        if (-not $s) { continue }
        $svc = Get-Service -Name $s.name -ErrorAction SilentlyContinue
        if (-not $svc) { $ok = $false; $parts += "$($s.name): không có"; continue }
        $start = Get-TWServiceStart $s.name
        $run = [string]$svc.Status -eq 'Running'
        $dis = $start -and [int]$start.Start -eq 4
        if (-not $run -or $dis) { $ok = $false }
        $parts += "$($s.name): $(if ($dis) { 'bị tắt' } elseif ($run) { 'đang chạy' } else { 'đã dừng' })"
    }
    foreach ($r in @($Fix.registry)) {
        if (-not $r) { continue }
        $v = Get-TWRegValue $r.path $r.name
        if (-not $v.Exists -or [string]$v.Value -ne [string]$r.value) { $ok = $false }
        $label = if ($r.path -like '*\Policies\*' -and @($Fix.registry | Where-Object { $_.name -eq $r.name }).Count -gt 1) { "$($r.name) (chính sách)" } else { $r.name }
        $parts += "$label = $(if ($v.Exists) { @($v.Value) -join ',' } else { 'chưa đặt' })"
    }
    $byUs = $false
    foreach ($r in @($Fix.registry)) { if ($r -and $state.ContainsKey("reg|$($r.path)|$($r.name)")) { $byUs = $true } }
    foreach ($s in @($Fix.services)) { if ($s -and $state.ContainsKey("svc|$($s.name)")) { $byUs = $true } }
    return [pscustomobject]@{ Ok = $ok; Text = ($parts -join ' · '); ByUs = $byUs }
}

# ---------- Ap dung / hoan tac ----------
function Restart-TWSpooler {
    try { Restart-Service -Name Spooler -Force -ErrorAction Stop; Write-TWLog 'Đã chạy lại Print Spooler' 'OK'; return $true }
    catch { Write-TWLog "Không chạy lại được Print Spooler: $($_.Exception.Message)" 'WARN'; return $false }
}

function Invoke-TWPrintFix($Fix) {
    if ($Fix.admin -ne $false -and -not (Test-TWAdmin)) { throw 'Cần mở LAWindows bằng quyền Administrator.' }
    $state = Read-TWState
    switch ($Fix.handler) {
        'NetworkPrivate' {
            foreach ($p in @(Get-TWActiveNetProfiles | Where-Object { [string]$_.NetworkCategory -eq 'Public' })) {
                Set-NetConnectionProfile -InterfaceIndex $p.InterfaceIndex -NetworkCategory Private -ErrorAction Stop
                $state["net|$($p.InstanceID)"] = 'Public'   # theo mang, khong theo card: cung card Wi-Fi co the vao mang khac
                Write-TWLog "Đã chuyển mạng $($p.InterfaceAlias) sang Private" 'OK'
            }
            Save-TWState $state; return $true
        }
        'FirewallSharing' {
            $off = @(Get-TWSharingFirewallRules | Where-Object { [string]$_.Enabled -ne 'True' })
            if ($off) {
                # Quy tac mac dinh cua Windows ap dung ca mang Public: bo Public di de khong mo chia se o Wi-Fi cong cong
                $prof = @(@($state['fw|profiles']) | Where-Object { $_ })
                foreach ($rule in $off) {
                    $pf = [string]$rule.Profile
                    if ($pf -ne 'Private') {
                        $rule | Set-NetFirewallRule -Profile $(if ($pf -match 'Any|Domain') { 'Domain', 'Private' } else { 'Private' }) -ErrorAction Stop
                        if (-not @($prof | Where-Object { $_ -like "$($rule.Name)|*" }).Count) { $prof += "$($rule.Name)|$pf" }
                    }
                }
                $off | Enable-NetFirewallRule -ErrorAction Stop
                $prev = @(@($state['fw|enabled']) | Where-Object { $_ })
                $state['fw|enabled'] = @(@($prev) + @($off | ForEach-Object { $_.Name }) | Select-Object -Unique)
                $state['fw|profiles'] = @($prof)
                Write-TWLog "Đã bật $($off.Count) quy tắc tường lửa chia sẻ máy in / khám phá mạng (mạng Private)" 'OK'
            }
            Save-TWState $state; return $true
        }
    }
    $ok = Invoke-TWTweakApply $Fix
    foreach ($s in @($Fix.services)) {
        if ($s -and $s.start -ne 'disabled') { try { Start-Service -Name $s.name -ErrorAction Stop } catch { Write-TWLog "Không chạy được dịch vụ $($s.name): $($_.Exception.Message)" 'WARN' } }
    }
    if ($Fix.restart -eq 'spooler') { [void](Restart-TWSpooler) }
    return $ok
}

function Undo-TWPrintFix($Fix) {
    if ($Fix.admin -ne $false -and -not (Test-TWAdmin)) { throw 'Cần mở LAWindows bằng quyền Administrator.' }
    $state = Read-TWState
    switch ($Fix.handler) {
        'NetworkPrivate' {
            $left = $false
            foreach ($k in @($state.Keys | Where-Object { $_ -like 'net|*' })) {
                $id = $k.Substring(4)
                # Ban 3.0.8 tro ve truoc ghi theo ten card mang
                $np = @(Get-NetConnectionProfile -ErrorAction SilentlyContinue | Where-Object { $_.InstanceID -eq $id -or $_.InterfaceAlias -eq $id })[0]
                if (-not $np) { Write-TWLog 'Chưa trả được một mạng về Public vì máy đang không kết nối mạng đó. Kết nối lại rồi bấm Hoàn tác.' 'WARN'; $left = $true; continue }
                try { Set-NetConnectionProfile -InterfaceIndex $np.InterfaceIndex -NetworkCategory Public -ErrorAction Stop; Write-TWLog "Đã trả mạng $($np.InterfaceAlias) về Public" 'OK'; $state.Remove($k) }
                catch { Write-TWLog "$($np.InterfaceAlias): $($_.Exception.Message)" 'WARN'; $left = $true }
            }
            Save-TWState $state; return (-not $left)
        }
        'FirewallSharing' {
            $names = @(@($state['fw|enabled']) | Where-Object { $_ })
            foreach ($n in $names) { Disable-NetFirewallRule -Name $n -ErrorAction SilentlyContinue }
            foreach ($x in @($state['fw|profiles'])) {
                if (-not $x) { continue }
                $c = $x.LastIndexOf('|')
                Set-NetFirewallRule -Name $x.Substring(0, $c) -Profile ($x.Substring($c + 1) -split ',\s*') -ErrorAction SilentlyContinue
            }
            if ($names) { Write-TWLog "Đã tắt lại $($names.Count) quy tắc tường lửa do LAWindows bật" 'OK' }
            $state.Remove('fw|enabled'); $state.Remove('fw|profiles'); Save-TWState $state; return $true
        }
    }
    $ok = Invoke-TWTweakRevert $Fix
    if ($Fix.restart -eq 'spooler') { [void](Restart-TWSpooler) }
    return $ok
}

# ---------- Kiem tra may chu in (tu may khach) ----------
function Test-TWTcpPort([string]$HostName, [int]$Port, [int]$TimeoutMs = 1200) {
    $c = New-Object Net.Sockets.TcpClient
    try {
        $ar = $c.BeginConnect($HostName, $Port, $null, $null)
        if (-not $ar.AsyncWaitHandle.WaitOne($TimeoutMs)) { return $false }
        $c.EndConnect($ar); return $true
    } catch { return $false } finally { $c.Close() }
}

# Chay trong runspace rieng (Invoke-TWBackground). Ten may hoac IP, khong co dau \\.
function Test-TWPrintServer([string]$Server) {
    $Server = $Server.Trim().TrimStart('\').Split('\')[0]
    $r = [pscustomobject]@{ Server = $Server; Address = ''; Ping = $false; Smb = $false; Rpc = $false; Printers = @(); Error = '' }
    try {
        $ar = [Net.Dns]::BeginGetHostAddresses($Server, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne(4000)) {
            $ips = @([Net.Dns]::EndGetHostAddresses($ar) | Where-Object { $_.AddressFamily -eq 'InterNetwork' })
            if ($ips) { $r.Address = [string]$ips[0] }
        }
    } catch {}
    if (-not $r.Address) { $r.Error = "Không tìm thấy máy '$Server' trong mạng. Thử dùng địa chỉ IP của máy cắm máy in."; return $r }
    try { $r.Ping = (New-Object Net.NetworkInformation.Ping).Send($r.Address, 1200).Status -eq 'Success' } catch {}
    $r.Smb = Test-TWTcpPort $r.Address 445
    $r.Rpc = Test-TWTcpPort $r.Address 135
    if (-not $r.Smb) { $r.Error = 'Cổng chia sẻ (445) của máy chủ bị chặn hoặc máy chủ chưa bật chia sẻ: trên máy cắm máy in, bấm "Kiểm tra" và sửa các mục Mạng Private, Tường lửa, Dịch vụ chia sẻ.'; return $r }
    try {
        $r.Printers = @(Get-Printer -ComputerName $Server -ErrorAction Stop | Where-Object { $_.Shared } | ForEach-Object { [pscustomobject]@{ Name = $_.Name; ShareName = $_.ShareName; Driver = $_.DriverName } })
    } catch {
        # Du phong: 'net view' (chi can SMB, khong can RPC cua dich vu in)
        $out = & net.exe view "\\$Server" 2>&1
        $r.Printers = @($out | ForEach-Object { if ($_ -match '^(.+?)\s{2,}Print\b') { [pscustomobject]@{ Name = $Matches[1].Trim(); ShareName = $Matches[1].Trim(); Driver = '' } } })
        if (-not $r.Printers) { $r.Error = "Không liệt kê được máy in của $($Server): $($_.Exception.Message)" }
    }
    return $r
}

# Lay ma loi dang 0x........ tu loi cua Add-Printer
function Get-TWPrintErrorCode($ErrorRecord) {
    $m = [string]$ErrorRecord.Exception.Message
    if ($m -match '0x[0-9a-fA-F]{8}') { return (ConvertTo-TWErrorCode $Matches[0]) }
    if ([string]$ErrorRecord.FullyQualifiedErrorId -match 'HRESULT (0x[0-9a-fA-F]{8})') { return (ConvertTo-TWErrorCode $Matches[1]) }
    $h = $ErrorRecord.Exception.HResult
    foreach ($p in @($ErrorRecord.Exception.ErrorData)) { try { if ($p.CimInstanceProperties['error_Code'].Value) { $h = $p.CimInstanceProperties['error_Code'].Value } } catch {} }   # UInt32: khong ep ve [int]
    if ($h) { return (ConvertTo-TWErrorCode ('{0:x8}' -f $h)) }
    return $null
}

# Chay trong runspace rieng nen khong ghi nhat ky o day (giao dien ghi sau).
function Add-TWSharedPrinter([string]$Connection) {
    try {
        Add-Printer -ConnectionName $Connection -ErrorAction Stop
        return [pscustomobject]@{ Ok = $true; Code = $null; Message = '' }
    } catch {
        $code = Get-TWPrintErrorCode $_
        return [pscustomobject]@{ Ok = $false; Code = $code; Message = $_.Exception.Message }
    }
}
