# LAWindows - Sua loi mang: xem trang thai card mang, doi DNS, kiem tra Internet, lam moi IP.

$script:TWDnsPresets = [ordered]@{
    auto       = @{ Name = 'Tự động (theo nhà mạng / router)'; Servers = @() }
    google     = @{ Name = 'Google – 8.8.8.8, 8.8.4.4'; Servers = @('8.8.8.8', '8.8.4.4') }
    cloudflare = @{ Name = 'Cloudflare – 1.1.1.1, 1.0.0.1'; Servers = @('1.1.1.1', '1.0.0.1') }
    quad9      = @{ Name = 'Quad9 (chặn web độc) – 9.9.9.9'; Servers = @('9.9.9.9', '149.112.112.112') }
    opendns    = @{ Name = 'OpenDNS – 208.67.222.222'; Servers = @('208.67.222.222', '208.67.220.220') }
}

# Card mang that dang ket noi (bo qua VPN, may ao): chi doi DNS tren cac card nay.
function Get-TWNetAdaptersForDns {
    $gw = @()
    try { $gw = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | ForEach-Object { $_.InterfaceIndex }) } catch {}
    return @(Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object {
            $_.Status -eq 'Up' -and $_.InterfaceDescription -notmatch 'Hyper-V|VirtualBox|VMware|Loopback|TAP-|Wintun|Tailscale|WireGuard|ZeroTier|Npcap' -and ($gw.Count -eq 0 -or $gw -contains $_.ifIndex)
        })
}

function Get-TWNetSummary {
    $lines = @()
    foreach ($a in (Get-TWNetAdaptersForDns)) {
        $cfg = Get-NetIPConfiguration -InterfaceIndex $a.ifIndex -ErrorAction SilentlyContinue
        $ip = @($cfg.IPv4Address | ForEach-Object { $_.IPAddress }) -join ', '
        $gw = @($cfg.IPv4DefaultGateway | ForEach-Object { $_.NextHop }) -join ', '
        $dns = @((Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses) -join ', '
        $dhcp = (Get-NetIPInterface -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).Dhcp
        $lines += "$($a.Name) ($($a.InterfaceDescription), $($a.LinkSpeed))"
        $lines += "    IP: $(if ($ip) { $ip } else { '–' }) $(if ($dhcp -eq 'Disabled') { '(IP tĩnh)' } else { '(DHCP)' }) · Cổng mặc định: $(if ($gw) { $gw } else { '–' }) · DNS: $(if ($dns) { $dns } else { '–' })"
    }
    if (-not $lines) { $lines = @('Không có card mạng nào đang kết nối.') }
    return ($lines -join "`n")
}

function Get-TWCurrentDnsPreset {
    $a = Get-TWNetAdaptersForDns | Select-Object -First 1
    if (-not $a) { return $null }
    $cur = @((Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses)
    foreach ($k in $script:TWDnsPresets.Keys) {
        $s = $script:TWDnsPresets[$k].Servers
        if ($s.Count -and $cur.Count -and $cur[0] -eq $s[0]) { return $k }
    }
    return $null
}

function Set-TWDnsPreset([string]$Key) {
    if (-not $script:TWDnsPresets.Contains($Key)) { throw "Không có bộ DNS '$Key'" }
    $p = $script:TWDnsPresets[$Key]
    $done = @()
    foreach ($a in (Get-TWNetAdaptersForDns)) {
        if ($p.Servers.Count) { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $p.Servers -ErrorAction Stop }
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
