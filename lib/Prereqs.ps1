# LAWindows - Thanh phan bo tro cua Windows (thu vien nhieu phan mem can): kiem tra thieu gi va cai thang tu Microsoft.
# Dung tot tren Windows 10 cu khong cap nhat duoc. File tai ve phai co chu ky so hop le cua Microsoft.

function Get-TWUninstallNames {
    $keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    return @(Get-ItemProperty $keys -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName } | ForEach-Object { "$($_.DisplayName)|$($_.DisplayVersion)" })
}
function Find-TWUninstall([string[]]$Names, [string]$Pattern) {
    $m = @($Names | Where-Object { ($_ -split '\|')[0] -match $Pattern })
    if (-not $m) { return $null }
    return (($m[0] -split '\|')[1])
}
function Get-TWVcRuntimeVersion([string]$Arch) {
    $k = if ($Arch -eq 'x64') { 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64' } else { 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\VisualStudio\14.0\VC\Runtimes\x86' }
    if (-not [Environment]::Is64BitOperatingSystem) { $k = 'HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x86' }
    $r = Get-ItemProperty $k -ErrorAction SilentlyContinue
    if ($r -and $r.Installed -eq 1) { return ('{0}.{1}.{2}' -f $r.Major, $r.Minor, $r.Bld) }
    return $null
}
function Get-TWWebView2Version {
    foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'HKCU:\Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}') {
        $v = (Get-ItemProperty $k -ErrorAction SilentlyContinue).pv; if ($v -and $v -ne '0.0.0.0') { return [string]$v }
    }
    return $null
}
# Kiem tra nhanh (chi doc registry) cac thanh phan can thiet – dung cho trang Suc khoe may
function Get-TWMissingEssentials {
    $m = @()
    if ([Environment]::Is64BitOperatingSystem -and -not (Get-TWVcRuntimeVersion 'x64')) { $m += 'Visual C++ 2015–2022 (x64)' }
    if (-not (Get-TWVcRuntimeVersion 'x86')) { $m += 'Visual C++ 2015–2022 (x86)' }
    if ([Environment]::OSVersion.Version.Build -ge 14393 -and [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue).Release -lt 528040) { $m += '.NET Framework 4.8' }
    if (-not (Get-TWWebView2Version)) { $m += 'WebView2 Runtime' }
    return $m
}
# Danh sach thanh phan. Detect: tra ve phien ban (chuoi) neu co, $null neu thieu. Need: build Windows toi thieu.
function Get-TWPrereqCatalog {
    $x64 = [Environment]::Is64BitOperatingSystem
    $list = @(
        [pscustomobject]@{ Key = 'vc14x64'; Name = 'Visual C++ 2015–2022 (x64)'; Group = 'Cần thiết'; Arch = 'x64'
            Desc = 'Thư viện chạy của rất nhiều phần mềm hiện nay (Zalo, Chrome, phần mềm kế toán…). Thiếu là phần mềm báo lỗi VCRUNTIME140.dll / MSVCP140.dll.'
            Url = 'https://aka.ms/vs/17/release/vc_redist.x64.exe'; Args = '/install /quiet /norestart'; MinBuild = 7601; MinVersion = '14.30'; Detect = { Get-TWVcRuntimeVersion 'x64' } }
        [pscustomobject]@{ Key = 'vc14x86'; Name = 'Visual C++ 2015–2022 (x86)'; Group = 'Cần thiết'; Arch = 'any'
            Desc = 'Bản 32-bit, cần cho phần mềm 32-bit (phần lớn phần mềm Việt, bộ gõ, phần mềm in ấn).'
            Url = 'https://aka.ms/vs/17/release/vc_redist.x86.exe'; Args = '/install /quiet /norestart'; MinBuild = 7601; MinVersion = '14.30'; Detect = { Get-TWVcRuntimeVersion 'x86' } }
        [pscustomobject]@{ Key = 'net48'; Name = '.NET Framework 4.8'; Group = 'Cần thiết'; Arch = 'any'
            Desc = 'Cần cho phần mềm viết bằng .NET (kê khai thuế HTKK, chữ ký số, nhiều phần mềm kế toán). Cài xong cần khởi động lại.'
            Url = 'https://go.microsoft.com/fwlink/?linkid=2088631'; Args = '/q /norestart'; MinBuild = 14393; MinVersion = ''
            Detect = { $r = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue); if ($r.Release -ge 528040) { [string]$r.Version } else { $null } } }
        [pscustomobject]@{ Key = 'webview2'; Name = 'Microsoft Edge WebView2 Runtime'; Group = 'Cần thiết'; Arch = 'any'
            Desc = 'Phần hiển thị web cho Teams, Outlook mới, Zalo và nhiều phần mềm khác. Windows 10 cũ thường chưa có.'
            Url = 'https://go.microsoft.com/fwlink/p/?LinkId=2124703'; Args = '/silent /install'; MinBuild = 7601; MinVersion = ''
            Detect = { Get-TWWebView2Version } }
        [pscustomobject]@{ Key = 'winget'; Name = 'winget (App Installer)'; Group = 'Cần thiết'; Arch = 'any'
            Desc = 'Trình cài phần mềm của Microsoft, dùng cho Thư viện và Cập nhật phần mềm. Cần Windows 10 1809 trở lên; máy cũ hơn LAWindows vẫn cài phần mềm trực tiếp được.'
            Url = ''; Args = ''; MinBuild = 17763; MinVersion = ''
            Detect = { if (Get-TWWingetPath -Refresh) { $p = Get-TWAppInstallerPackage; if ($p -and $p -isnot [string]) { [string]$p.Version } else { 'có' } } else { $null } } }
        [pscustomobject]@{ Key = 'dx9'; Name = 'DirectX 9.0c (bổ sung)'; Group = 'Thường dùng'; Arch = 'any'
            Desc = 'Thư viện đồ họa cũ cho game và phần mềm cũ (lỗi thiếu d3dx9_43.dll, xinput1_3.dll). Bộ cài tự tải phần còn thiếu.'
            Url = 'https://download.microsoft.com/download/1/7/1/1718CCC4-6315-4D8E-9543-8E28A4E18C4C/dxwebsetup.exe'; Args = '/Q'; MinBuild = 7601; MinVersion = ''
            Detect = { if (Test-Path -LiteralPath (Join-Path $env:WINDIR 'System32\d3dx9_43.dll')) { 'June 2010' } else { $null } } }
        [pscustomobject]@{ Key = 'netdesk8'; Name = '.NET Desktop Runtime 8'; Group = 'Thường dùng'; Arch = 'any'
            Desc = 'Cần cho phần mềm .NET đời mới (một số phần mềm hóa đơn điện tử, công cụ văn phòng).'
            Url = ''; Package = 'Microsoft.DotNet.DesktopRuntime.8'; Args = ''; MinBuild = 14393; MinVersion = ''
            Detect = { $d = @(Get-ChildItem (Join-Path $env:ProgramFiles 'dotnet\shared\Microsoft.WindowsDesktop.App') -Directory -Filter '8.*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending); if ($d) { $d[0].Name } else { $null } } }
    )
    # Visual C++ doi cu cho phan mem cu
    foreach ($o in @(
            @('2013', 'https://aka.ms/highdpimfc2013x64enu', 'https://aka.ms/highdpimfc2013x86enu', '/install /quiet /norestart', 'Microsoft Visual C\+\+ 2013 (x64 )?Redistributable \(?{0}\)?|Microsoft Visual C\+\+ 2013 {0} (Minimum|Additional) Runtime'),
            @('2012', 'https://download.microsoft.com/download/1/6/B/16B06F60-3B20-4FF2-B699-5E9B7962F9AE/VSU_4/vcredist_x64.exe', 'https://download.microsoft.com/download/1/6/B/16B06F60-3B20-4FF2-B699-5E9B7962F9AE/VSU_4/vcredist_x86.exe', '/install /quiet /norestart', 'Microsoft Visual C\+\+ 2012 Redistributable \({0}\)|Microsoft Visual C\+\+ 2012 {0} (Minimum|Additional) Runtime'),
            @('2010', 'https://download.microsoft.com/download/1/6/5/165255E7-1014-4D0A-B094-B6A430A6BFFC/vcredist_x64.exe', 'https://download.microsoft.com/download/1/6/5/165255E7-1014-4D0A-B094-B6A430A6BFFC/vcredist_x86.exe', '/q /norestart', 'Microsoft Visual C\+\+ 2010\s+{0} Redistributable'),
            @('2008', 'https://download.microsoft.com/download/5/D/8/5D8C65CB-C849-4025-8E95-C3966CAFD8AE/vcredist_x64.exe', 'https://download.microsoft.com/download/5/D/8/5D8C65CB-C849-4025-8E95-C3966CAFD8AE/vcredist_x86.exe', '/q', 'Microsoft Visual C\+\+ 2008 Redistributable - {0}'))) {
        foreach ($a in $(if ($x64) { 'x64', 'x86' } else { , 'x86' })) {
            $pat = $o[4] -f $a
            $list += [pscustomobject]@{ Key = "vc$($o[0])$a"; Name = "Visual C++ $($o[0]) ($a)"; Group = 'Thường dùng'; Arch = $a
                Desc = "Thư viện cho phần mềm cũ viết bằng Visual Studio $($o[0]) (lỗi thiếu msvcr$(@{ '2013' = '120'; '2012' = '110'; '2010' = '100'; '2008' = '90' }[$o[0]]).dll)."
                Url = $(if ($a -eq 'x64') { $o[1] } else { $o[2] }); Args = $o[3]; MinBuild = 7601; MinVersion = ''
                Detect = [scriptblock]::Create("Find-TWUninstall `$script:TWPrereqNames '$($pat -replace "'", "''")'") }
        }
    }
    if (-not $x64) { $list = @($list | Where-Object { $_.Arch -ne 'x64' }) }
    return $list
}
function Get-TWPrereqStatus {
    $script:TWPrereqNames = Get-TWUninstallNames
    $build = [Environment]::OSVersion.Version.Build
    foreach ($p in Get-TWPrereqCatalog) {
        Invoke-TWPump
        $v = $null; try { $v = & $p.Detect } catch {}
        $state = if ($build -lt $p.MinBuild) { 'Không hỗ trợ' }
        elseif (-not $v) { 'Thiếu' }
        elseif ($p.MinVersion -and ([version]($v -replace '[^\d.]', '' -replace '^\.|\.$', '') -lt [version]$p.MinVersion)) { 'Cũ' }
        else { 'Đã có' }
        $p | Add-Member -NotePropertyName Version -NotePropertyValue ([string]$v) -Force
        $p | Add-Member -NotePropertyName State -NotePropertyValue $state -Force
        $p
    }
}
function Test-TWMicrosoftSigned([string]$Path) {
    $s = Get-AuthenticodeSignature -LiteralPath $Path
    return ($s.Status -eq 'Valid' -and $s.SignerCertificate.Subject -match 'O=Microsoft Corporation')
}
function Install-TWPrereq($Item) {
    if ($Item.Key -eq 'winget') { [void](Install-TWWinget); return [pscustomobject]@{ Success = $true; Message = 'Đã cài' } }
    if ($Item.Package) { return (Install-TWDirectPackage $Item.Package $Item.Name) }
    $work = Join-Path $env:TEMP ('LAWindows-prq-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    try {
        $file = Join-Path $work "$($Item.Key).exe"
        Invoke-TWDownload $Item.Url $file $Item.Name
        if (-not (Test-TWMicrosoftSigned $file)) { throw 'File tải về không có chữ ký hợp lệ của Microsoft – đã hủy. (Windows cũ thiếu chứng chỉ gốc: chạy Windows Update hoặc cập nhật chứng chỉ.)' }
        Set-TWProgress "Đang cài $($Item.Name)…"
        $code = Invoke-TWInstallerProcess $file $Item.Args
        if ($null -eq $code) { return [pscustomobject]@{ Success = $false; Message = 'Đã dừng chờ' } }
        $ok = $code -in 0, 3010, 1641, 1638, 5100
        $msg = switch ($code) { 0 { 'Đã cài xong' } 3010 { 'Đã cài – cần khởi động lại' } 1641 { 'Đã cài – cần khởi động lại' } 1638 { 'Đã có bản mới hơn' } 5100 { 'Đã có bản mới hơn' } default { 'Lỗi (mã {0})' -f $code } }
        if ($code -eq 5100) { $ok = $true }
        Write-TWLog "$($Item.Name): $msg" ($(if ($ok) { 'OK' } else { 'ERROR' }))
        return [pscustomobject]@{ Success = $ok; Message = $msg }
    } catch {
        Write-TWLog "$($Item.Name): $($_.Exception.Message)" 'ERROR'
        return [pscustomobject]@{ Success = $false; Message = $_.Exception.Message }
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
