# LAWindows - Sua loi mang: xem trang thai card mang, doi DNS, kiem tra Internet, lam moi IP.

$script:TWDnsPresets = [ordered]@{
    auto       = @{ Name = 'Tự động (theo nhà mạng / router)'; Servers = @() }
    google     = @{ Name = 'Google – 8.8.8.8, 8.8.4.4'; Servers = @('8.8.8.8', '8.8.4.4'); V6 = @('2001:4860:4860::8888', '2001:4860:4860::8844') }
    cloudflare = @{ Name = 'Cloudflare – 1.1.1.1, 1.0.0.1'; Servers = @('1.1.1.1', '1.0.0.1'); V6 = @('2606:4700:4700::1111', '2606:4700:4700::1001') }
    quad9      = @{ Name = 'Quad9 (chặn web độc) – 9.9.9.9'; Servers = @('9.9.9.9', '149.112.112.112'); V6 = @('2620:fe::fe', '2620:fe::9') }
    opendns    = @{ Name = 'OpenDNS – 208.67.222.222'; Servers = @('208.67.222.222', '208.67.220.220'); V6 = @('2620:119:35::35', '2620:119:53::53') }
}

# Card mang that dang ket noi (bo qua VPN, may ao): chi doi DNS tren cac card nay.
# Doc bang .NET (~50 ms) thay Get-NetAdapter / Get-NetIPConfiguration (~2 giay)
function Get-TWNetAdaptersForDns {
    $up = @(foreach ($n in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        if ($n.OperationalStatus -ne 'Up' -or $n.NetworkInterfaceType -in 'Loopback', 'Tunnel') { continue }
        $p = $n.GetIPProperties(); $v4 = $null; try { $v4 = $p.GetIPv4Properties() } catch {}
        if (-not $v4) { continue }
        $bps = [double]$n.Speed
        [pscustomobject]@{
            Name = $n.Name; InterfaceDescription = $n.Description; ifIndex = $v4.Index; InterfaceGuid = $n.Id; Type = [string]$n.NetworkInterfaceType; Dhcp = [bool]$v4.IsDhcpEnabled
            LinkSpeed = $(if ($bps -ge 1e9) { '{0:0.#} Gbps' -f ($bps / 1e9) } elseif ($bps -ge 1e6) { '{0:0.#} Mbps' -f ($bps / 1e6) } else { '{0:0} Kbps' -f ($bps / 1e3) })
            Ip = @($p.UnicastAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' } | ForEach-Object { [string]$_.Address })
            Gateway = @($p.GatewayAddresses | Where-Object { $_.Address.AddressFamily -eq 'InterNetwork' -and [string]$_.Address -ne '0.0.0.0' } | ForEach-Object { [string]$_.Address })
            Dns = @($p.DnsAddresses | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | ForEach-Object { [string]$_ })
        }
    })
    $hasGw = @($up | Where-Object { $_.Gateway.Count }).Count -gt 0
    return @($up | Where-Object {
            $_.Type -ne 'Ppp' -and $_.InterfaceDescription -notmatch 'Hyper-V|VirtualBox|VMware|Loopback|TAP-|Wintun|Tailscale|WireGuard|ZeroTier|Npcap' -and (-not $hasGw -or $_.Gateway.Count)
        })
}
function Get-TWNetSummary {
    $lines = @()
    foreach ($a in (Get-TWNetAdaptersForDns)) {
        $or = { param($v) if (@($v).Count) { $v -join ', ' } else { '–' } }
        $lines += "$($a.Name) ($($a.InterfaceDescription), $($a.LinkSpeed))"
        $lines += "    IP: $(& $or $a.Ip) $(if ($a.Dhcp) { '(DHCP)' } else { '(IP tĩnh)' }) · Cổng mặc định: $(& $or $a.Gateway) · DNS: $(& $or $a.Dns)"
    }
    if (-not $lines) { $lines = @('Không có card mạng nào đang kết nối.') }
    return ($lines -join "`n")
}

# DNS dat tay tren card (rong = dang lay tu dong tu router)
function Get-TWStaticDns($Adapter) {
    $out = @()
    foreach ($k in 'Tcpip', 'Tcpip6') {
        $v = [string](Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Services\$k\Parameters\Interfaces\$($Adapter.InterfaceGuid)" -ErrorAction SilentlyContinue).NameServer
        $out += @($v -split '[,\s]+' | Where-Object { $_ })
    }
    return @($out)
}
function Get-TWCurrentDnsPreset {
    $a = Get-TWNetAdaptersForDns | Select-Object -First 1
    if (-not $a) { return $null }
    $cur = @(Get-TWStaticDns $a)
    if (-not $cur.Count) { return 'auto' }
    foreach ($k in $script:TWDnsPresets.Keys) {
        $s = $script:TWDnsPresets[$k].Servers
        if ($s.Count -and $cur[0] -eq $s[0]) { return $k }
    }
    return $null
}
# DNS rieng (vd DNS cong ty) truoc khi LAWindows doi: danh sach dia chi, rong neu khong co
function Get-TWPreviousDns {
    $state = Read-TWState
    foreach ($a in (Get-TWNetAdaptersForDns)) { $p = @(@($state["dns|$($a.InterfaceGuid)"]) | Where-Object { $_ }); if ($p.Count) { return $p } }
    return @()
}

# Key: ten bo DNS, hoac 'previous' = tra ve DNS rieng da luu
function Set-TWDnsPreset([string]$Key) {
    if ($Key -ne 'previous' -and -not $script:TWDnsPresets.Contains($Key)) { throw "Không có bộ DNS '$Key'" }
    $p = if ($Key -eq 'previous') { @{ Name = 'DNS trước đó'; Servers = @() } } else { $script:TWDnsPresets[$Key] }
    $state = Read-TWState
    $ads = @(Get-TWNetAdaptersForDns)
    if ($Key -eq 'auto') {
        # IP tinh khong co DHCP de cap DNS: xoa DNS la mat mang
        foreach ($a in $ads) {
            if (-not $a.Dhcp) {
                throw "Card '$($a.Name)' dùng IP tĩnh nên không tự nhận được DNS; chuyển sang Tự động sẽ mất mạng. Hãy chọn một bộ DNS trong danh sách."
            }
        }
    }
    $known = @($script:TWDnsPresets.Values | ForEach-Object { $_.Servers } | Where-Object { $_ })
    $done = @()
    foreach ($a in $ads) {
        $sk = "dns|$($a.InterfaceGuid)"
        $cur = @(Get-TWStaticDns $a)
        if ($cur.Count -and $known -notcontains $cur[0]) { $state[$sk] = @($cur); Save-TWState $state }
        $srv = @($p.Servers)
        if ($Key -eq 'previous') { $srv = @(@($state[$sk]) | Where-Object { $_ }); if (-not $srv.Count) { continue } }
        elseif ($srv.Count -and @(Get-NetIPAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv6 -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -match '^[23]' }).Count) { $srv += @($p.V6) }   # mang co IPv6: doi ca DNS IPv6
        if ($srv.Count) { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $srv -ErrorAction Stop }
        else { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses -ErrorAction Stop }
        $done += $a.Name
    }
    Clear-DnsClientCache -ErrorAction SilentlyContinue
    Write-TWLog "Đổi DNS thành '$($p.Name)' trên: $($done -join ', ')" 'OK'
    return $done
}

# Kiem tra Internet tung buoc: co cong mac dinh, ping ra ngoai, phan giai ten mien, tai trang kiem tra cua Microsoft.
$script:TWInternetTest = {
    $r = [ordered]@{}
    $gw = $null
    try { $gw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | Sort-Object RouteMetric | Select-Object -First 1).NextHop } catch {}
    $r.Gateway = $gw
    $r.GatewayPing = $(if ($gw) { [bool](Test-Connection -ComputerName $gw -Count 1 -Quiet -ErrorAction SilentlyContinue) } else { $false })
    $r.Ping = [bool](Test-Connection -ComputerName '1.1.1.1' -Count 2 -Quiet -ErrorAction SilentlyContinue)
    try { $r.Dns = [bool]([Net.Dns]::GetHostAddresses('www.google.com')) } catch { $r.Dns = $false }
    try {
        $w = [Net.WebRequest]::Create('http://www.msftconnecttest.com/connecttest.txt'); $w.Timeout = 6000
        $resp = $w.GetResponse(); $sr = New-Object IO.StreamReader $resp.GetResponseStream(); $txt = $sr.ReadToEnd(); $resp.Close()
        $r.Http = ($txt -like 'Microsoft Connect Test*')
    } catch { $r.Http = $false }
    [pscustomobject]$r
}

function Format-TWInternetTest($R) {
    $ok = { param($b) if ($b) { '✓' } else { '✗' } }
    $lines = @(
        "$(& $ok ([bool]$R.Gateway)) Cổng mặc định (router): $(if ($R.Gateway) { "$($R.Gateway)$(if (-not $R.GatewayPing) { ' – không trả lời ping' })" } else { 'không có – kiểm tra dây mạng / Wi-Fi' })",
        "$(& $ok $R.Ping) Ping ra Internet (1.1.1.1)",
        "$(& $ok $R.Dns) Phân giải tên miền (DNS)",
        "$(& $ok $R.Http) Truy cập web"
    )
    $hint = if (-not $R.Gateway) { 'Máy chưa kết nối mạng: cắm lại dây / kết nối lại Wi-Fi, hoặc thử Đặt lại mạng.' }
    elseif ($R.Ping -and -not $R.Dns) { 'Có Internet nhưng lỗi DNS: đổi DNS sang Google hoặc Cloudflare rồi thử lại.' }
    elseif (-not $R.Ping -and -not $R.Http) { 'Không ra được Internet: khởi động lại router/modem, hoặc thử Làm mới IP / Đặt lại mạng.' }
    elseif (-not $R.Http) { 'Ping được nhưng không vào web: kiểm tra proxy, VPN hoặc phần mềm diệt virus.' }
    else { 'Kết nối Internet bình thường.' }
    return (($lines + @('', $hint)) -join "`n")
}
