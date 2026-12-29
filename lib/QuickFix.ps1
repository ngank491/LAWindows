# LAWindows - Sua loi nhanh: moi loi hay gap co mot nut sua, chi dung lenh co san cua Windows.
# Cac buoc chay o runspace rieng (Invoke-TWBackground) va tra ve dong nhat ky; khong dung bien $script: ben trong.

# Chay mot lenh, tra ve "> lenh" + ket qua.
function Invoke-TWFixCmd([string]$Exe, [string]$Arguments) {
    "> $Exe $Arguments"
    try {
        $psi = New-Object Diagnostics.ProcessStartInfo $Exe, $Arguments
        $psi.UseShellExecute = $false; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.CreateNoWindow = $true
        $enc = [Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage)
        $psi.StandardOutputEncoding = $enc; $psi.StandardErrorEncoding = $enc
        $p = [Diagnostics.Process]::Start($psi)
        $o = $p.StandardOutput.ReadToEnd(); $e = $p.StandardError.ReadToEnd(); $p.WaitForExit()
        foreach ($l in (($o + "`n" + $e) -split "`r?`n")) { if ($l.Trim()) { '  ' + $l.Trim() } }
        if ($p.ExitCode -ne 0) { "  (mã thoát $($p.ExitCode))" }
    } catch { "  Lỗi: $($_.Exception.Message)" }
}

function Stop-TWFixService([string[]]$Names) {
    foreach ($n in $Names) {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if (-not $s -or $s.Status -eq 'Stopped') { continue }
        try { Stop-Service -Name $n -Force -ErrorAction Stop; $s.WaitForStatus('Stopped', [TimeSpan]::FromSeconds(30)); "Đã dừng dịch vụ $n" }
        catch { "Không dừng được dịch vụ ${n}: $($_.Exception.Message)" }
    }
}

function Start-TWFixService([string[]]$Names) {
    foreach ($n in $Names) {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if (-not $s -or $s.StartType -eq 'Disabled' -or $s.Status -eq 'Running') { continue }
        try { Start-Service -Name $n -ErrorAction Stop; "Đã chạy lại dịch vụ $n" } catch { "Không chạy được dịch vụ ${n}: $($_.Exception.Message)" }
    }
}

# Doi ten thu muc bo dem thanh <ten>.old (xoa ban .old cu do lan sua truoc tao ra).
function Rename-TWFixFolder([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return }
    $old = "$Path.old"
    if (Test-Path -LiteralPath $old) { Remove-Item -LiteralPath $old -Recurse -Force -ErrorAction SilentlyContinue }
    try { Rename-Item -LiteralPath $Path -NewName (Split-Path $old -Leaf) -ErrorAction Stop; "Đã đổi tên $Path → $(Split-Path $old -Leaf)" }
    catch { "Không đổi tên được ${Path}: $($_.Exception.Message)" }
}

function Get-TWQuickFixes {
    return @(
        [pscustomobject]@{ Id = 'wu'; Name = 'Windows Update bị kẹt'; Admin = $true; Reboot = $false
            Desc = 'Cập nhật đứng ở 0% hoặc báo lỗi mãi. Dừng dịch vụ cập nhật, làm mới bộ đệm SoftwareDistribution và catroot2 rồi chạy lại; Windows sẽ tải lại danh sách cập nhật.'
            Funcs = @('Stop-TWFixService', 'Start-TWFixService', 'Rename-TWFixFolder')
            Script = {
                $svc = 'wuauserv', 'bits', 'cryptsvc', 'msiserver', 'usosvc'
                try {
                    Stop-TWFixService $svc
                    Rename-TWFixFolder (Join-Path $env:WINDIR 'SoftwareDistribution')
                    Rename-TWFixFolder (Join-Path $env:WINDIR 'System32\catroot2')
                } finally { Start-TWFixService $svc }   # ke ca khi bam Dung giua chung
                'Xong. Mở Cài đặt → Windows Update và bấm Kiểm tra bản cập nhật.'
            }
        }
        [pscustomobject]@{ Id = 'net'; Name = 'Mất mạng, lỗi DNS, web không vào được'; Admin = $true; Reboot = $true
            Desc = 'Xóa bộ nhớ đệm DNS, đặt lại Winsock và TCP/IP, xin lại địa chỉ IP. Mạng sẽ ngắt vài giây (UltraViewer, TeamViewer, AnyDesk đang kết nối sẽ bị ngắt); cần khởi động lại máy để hoàn tất. Máy đặt IP tĩnh sẽ được giữ nguyên IP.'
            Funcs = @('Invoke-TWFixCmd')
            Script = {
                Invoke-TWFixCmd 'ipconfig.exe' '/flushdns'
                Invoke-TWFixCmd 'netsh.exe' 'winsock reset'
                # 'netsh int ip reset' va release/renew xoa IP tinh, DNS tu dat (hay gap o van phong): bo qua neu co
                $static = @()
                try {
                    # Chi tinh card co cong mac dinh (LAN/Wi-Fi that); card VPN nhu Tailscale cung la IP tinh nhung khong co
                    $gw = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction Stop | ForEach-Object { $_.InterfaceIndex })
                    $static = @(Get-NetIPInterface -AddressFamily IPv4 -Dhcp Disabled -ConnectionState Connected -ErrorAction Stop |
                        Where-Object { $gw -contains $_.InterfaceIndex } | ForEach-Object { $_.InterfaceAlias })
                } catch {}
                if ($static.Count) {
                    "Card mạng đặt IP tĩnh: $($static -join ', ') – giữ nguyên cấu hình IP, bỏ qua bước đặt lại TCP/IP và xin lại IP."
                } else {
                    Invoke-TWFixCmd 'netsh.exe' 'int ip reset'
                    try { Invoke-TWFixCmd 'ipconfig.exe' '/release' } finally { Invoke-TWFixCmd 'ipconfig.exe' '/renew' }   # bam Dung giua chung van xin lai IP
                }
            }
        }
        [pscustomobject]@{ Id = 'prtsc'; Name = 'Phím PrintScreen không chụp được màn hình'; Admin = $true; Reboot = $false
            Desc = 'Trên Windows 11, PrintScreen mở Snipping Tool. Cho Snipping Tool chạy nền, bật lại "Dùng phím Print Screen để chụp màn hình" và kiểm tra Snipping Tool còn trên máy.'
            Funcs = @()
            Script = {
                $pfn = 'Microsoft.ScreenSketch_8wekyb3d8bbwe'
                $pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy'
                $deny = (Get-ItemProperty -LiteralPath $pol -Name LetAppsRunInBackground -ErrorAction SilentlyContinue).LetAppsRunInBackground
                if ($deny -eq 2) {
                    $cur = @((Get-ItemProperty -LiteralPath $pol -Name LetAppsRunInBackground_ForceAllowTheseApps -ErrorAction SilentlyContinue).LetAppsRunInBackground_ForceAllowTheseApps | Where-Object { $_ })
                    if ($cur -notcontains $pfn) { Set-ItemProperty -LiteralPath $pol -Name LetAppsRunInBackground_ForceAllowTheseApps -Value ([string[]]($cur + $pfn)) -Type MultiString; 'Đã cho Snipping Tool chạy nền (chính sách chặn ứng dụng chạy nền đang bật)' }
                    else { 'Snipping Tool đã được chạy nền' }
                }
                $bg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications\' + $pfn
                if (Test-Path -LiteralPath $bg) { Remove-ItemProperty -LiteralPath $bg -Name Disabled, DisabledByUser -ErrorAction SilentlyContinue; 'Đã bỏ chặn chạy nền của Snipping Tool trong Cài đặt' }
                Set-ItemProperty -LiteralPath 'HKCU:\Control Panel\Keyboard' -Name PrintScreenKeyForSnippingEnabled -Value 1 -Type DWord
                'Đã bật "Dùng phím Print Screen để mở Snipping Tool"'
                if (Get-AppxPackage -Name Microsoft.ScreenSketch -ErrorAction SilentlyContinue) { 'Snipping Tool có trên máy. Đăng xuất rồi đăng nhập lại (hoặc khởi động lại) nếu phím vẫn chưa chạy.' }
                else { 'Máy chưa có Snipping Tool: cài lại từ Microsoft Store (tìm "Snipping Tool"). Trong lúc chờ, dùng Win + Shift + S.' }
            }
        }
        [pscustomobject]@{ Id = 'store'; Name = 'Microsoft Store không mở / không tải được'; Admin = $false; Reboot = $false
            Desc = 'Xóa bộ đệm của Store (wsreset) và đăng ký lại ứng dụng Store cho tài khoản này. Store sẽ tự mở khi xong.'
            Funcs = @()
            Script = {
                $pkg = Get-AppxPackage -Name Microsoft.WindowsStore -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($pkg) {
                    try { Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $pkg.InstallLocation 'AppxManifest.xml') -ErrorAction Stop; 'Đã đăng ký lại Microsoft Store' }
                    catch { "Đăng ký lại Store: $($_.Exception.Message)" }
                } else { 'Máy này không có Microsoft Store (có thể là bản LTSC).' }
                if (Test-Path (Join-Path $env:WINDIR 'System32\wsreset.exe')) { Start-Process wsreset.exe; 'Đã chạy wsreset – Store sẽ tự mở sau ít giây.' }
            }
        }
        [pscustomobject]@{ Id = 'print'; Name = 'Máy in kẹt lệnh in'; Admin = $true; Reboot = $false
            Desc = 'Lệnh in đứng mãi, không in được cũng không xóa được. Dừng dịch vụ in, xóa hàng đợi in rồi chạy lại.'
            Funcs = @('Stop-TWFixService', 'Start-TWFixService')
            Script = {
                try {
                    Stop-TWFixService 'Spooler'
                    $q = Join-Path $env:WINDIR 'System32\spool\PRINTERS'
                    $files = @(Get-ChildItem -LiteralPath $q -File -Force -ErrorAction SilentlyContinue)
                    $n = 0
                    foreach ($f in $files) { try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $n++ } catch {} }
                    "Đã xóa $n/$($files.Count) file trong hàng đợi in"
                } finally { Start-TWFixService 'Spooler' }
            }
        }
        [pscustomobject]@{ Id = 'icon'; Name = 'Biểu tượng hoặc ảnh thu nhỏ hiển thị sai'; Admin = $false; Reboot = $false
            Desc = 'Biểu tượng trắng, sai hình hoặc ảnh thu nhỏ không hiện. Xóa bộ đệm biểu tượng và ảnh thu nhỏ, khởi động lại File Explorer (thanh tác vụ tắt vài giây).'
            Funcs = @()
            Script = {
                try {
                Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force
                Start-Sleep -Milliseconds 1200
                $n = 0
                $files = @(Get-Item -LiteralPath (Join-Path $env:LOCALAPPDATA 'IconCache.db') -Force -ErrorAction SilentlyContinue) +
                    @(Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Explorer') -Force -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'iconcache_*.db' -or $_.Name -like 'thumbcache_*.db' })
                foreach ($f in $files) { if ($f) { try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $n++ } catch {} } }
                "Đã xóa $n file bộ đệm biểu tượng/ảnh thu nhỏ"
                } finally { if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe } }   # bam Dung giua chung van mo lai thanh tac vu
                'Đã mở lại File Explorer'
            }
        }
        [pscustomobject]@{ Id = 'sound'; Name = 'Mất âm thanh'; Admin = $true; Reboot = $false
            Desc = 'Loa không kêu dù âm lượng đã bật. Khởi động lại dịch vụ âm thanh của Windows (Windows Audio và Audio Endpoint Builder).'
            Funcs = @()
            Script = {
                foreach ($n in 'AudioEndpointBuilder', 'Audiosrv') {
                    try { Restart-Service -Name $n -Force -ErrorAction Stop; "Đã khởi động lại $n" } catch { "Không khởi động lại được ${n}: $($_.Exception.Message)" }
                }
            }
        }
        [pscustomobject]@{ Id = 'time'; Name = 'Đồng hồ sai giờ'; Admin = $true; Reboot = $false
            Desc = 'Giờ máy sai làm web báo lỗi chứng chỉ, phần mềm báo hết hạn. Đồng bộ lại giờ với máy chủ thời gian của Windows.'
            Funcs = @('Invoke-TWFixCmd')
            Script = {
                $s = Get-Service w32time -ErrorAction SilentlyContinue
                if ($s -and $s.StartType -eq 'Disabled') { Set-Service w32time -StartupType Manual; 'Đã bật lại dịch vụ Windows Time' }
                if ($s -and $s.Status -ne 'Running') { try { Start-Service w32time -ErrorAction Stop } catch {} }
                Invoke-TWFixCmd 'w32tm.exe' '/resync /force'
                "Giờ hiện tại: $((Get-Date).ToString('dd/MM/yyyy HH:mm:ss'))"
            }
        }
        [pscustomobject]@{ Id = 'search'; Name = 'Start Menu hoặc ô tìm kiếm không phản hồi'; Admin = $false; Reboot = $false
            Desc = 'Bấm Start không mở, ô tìm kiếm trắng hoặc không gõ được. Khởi động lại các thành phần Start và Tìm kiếm (Windows tự mở lại).'
            Funcs = @()
            Script = {
                foreach ($n in 'StartMenuExperienceHost', 'SearchHost', 'SearchApp', 'SearchUI', 'ShellExperienceHost') {
                    $p = @(Get-Process -Name $n -ErrorAction SilentlyContinue)
                    if ($p) { $p | Stop-Process -Force -ErrorAction SilentlyContinue; "Đã khởi động lại $n" }
                }
                'Xong. Bấm Start để thử lại.'
            }
        }
    )
}

# Chay mot ban sua loi o runspace rieng. Tra ve cac dong nhat ky.
function Invoke-TWQuickFix($Fix) {
    if ($Fix.Admin -and -not (Test-TWAdmin)) { throw 'Cần quyền Administrator để sửa lỗi này.' }
    Write-TWLog "Sửa lỗi: $($Fix.Name)"
    $lines = @(Invoke-TWBackground -Script $Fix.Script -Functions @($Fix.Funcs) -Status "Đang sửa: $($Fix.Name)…")
    foreach ($l in $lines) { Write-TWLog "   $l" }
    Write-TWLog "Đã chạy xong: $($Fix.Name)$(if ($Fix.Reboot) { ' – cần khởi động lại máy' })" 'OK'
    return $lines
}
