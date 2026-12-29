# LAWindows - Cai phan mem hang loat bang winget (kieu WinUtil).

function Get-TWAppCatalog { return @(Import-TWJson 'data\apps.json') }

# Goi "App Installer" (chua winget). Windows 10 cu: khong co goi nay hoac ban qua cu, nhung van co loi tat winget.exe
# gia trong %LOCALAPPDATA%\Microsoft\WindowsApps – chay no se mo Microsoft Store doi cai App Installer.
$script:TWWingetMinPkg = [version]'1.21.0.0'     # App Installer 1.21 = winget 1.6 (co --disable-interactivity)
function Get-TWAppInstallerPackage {
    try { return @(Get-AppxPackage -Name Microsoft.DesktopAppInstaller -ErrorAction Stop | Sort-Object { [version]$_.Version } -Descending)[0] }
    catch { return 'unknown' }
}
function Get-TWWingetPath([switch]$Refresh) {
    if (-not $Refresh -and $script:TWWingetChecked) { return $script:TWWingetPathCache }
    $path = $null
    $pkg = Get-TWAppInstallerPackage
    if ($pkg -is [string]) {
        # Khong doc duoc danh sach goi (vd chay duoi tai khoan khac): chi tin winget.exe that trong WindowsApps
        $p = Get-ChildItem -Path "$env:ProgramFiles\WindowsApps\Microsoft.DesktopAppInstaller_*__8wekyb3d8bbwe\winget.exe" -ErrorAction SilentlyContinue |
            Sort-Object FullName -Descending | Select-Object -First 1
        if ($p) { $path = $p.FullName }
    } elseif ($pkg -and [version]$pkg.Version -ge $script:TWWingetMinPkg) {
        $alias = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\winget.exe'
        $inPkg = Join-Path $pkg.InstallLocation 'winget.exe'
        if (Test-Path -LiteralPath $alias) { $path = $alias } elseif (Test-Path -LiteralPath $inPkg) { $path = $inPkg }
    }
    $script:TWWingetPathCache = $path; $script:TWWingetChecked = $true
    return $path
}
# Ly do chua dung duoc winget (de hien cho nguoi dung)
function Get-TWWingetProblem {
    if (Get-TWWingetPath) { return '' }
    $build = [Environment]::OSVersion.Version.Build
    if ($build -lt 17763) { return "Windows này (build $build) không dùng được winget – LAWindows cài trực tiếp từ bộ cài gốc của từng phần mềm (kiểm tra mã SHA-256)." }
    $pkg = Get-TWAppInstallerPackage
    if ($pkg -and $pkg -isnot [string]) { return "App Installer trên máy quá cũ ($($pkg.Version)) – khi cài, LAWindows hỏi cập nhật winget hoặc cài trực tiếp từ bộ cài gốc." }
    return 'Máy chưa có winget – khi cài, LAWindows hỏi cài winget hoặc cài trực tiếp từ bộ cài gốc.'
}
# Cai / cap nhat winget tu ban phat hanh chinh thuc tren GitHub (khong can Microsoft Store). Can Windows 10 1809+.
function Install-TWWinget {
    $build = [Environment]::OSVersion.Version.Build
    if ($build -lt 17763) { throw "Windows 10 bản quá cũ (build $build) – winget cần Windows 10 1809 (build 17763) trở lên. Hãy cập nhật Windows rồi thử lại." }
    $arch = switch ($env:PROCESSOR_ARCHITECTURE) { 'ARM64' { 'arm64' } 'x86' { if ($env:PROCESSOR_ARCHITEW6432 -eq 'AMD64') { 'x64' } else { 'x86' } } default { 'x64' } }
    $base = 'https://github.com/microsoft/winget-cli/releases/latest/download/'
    $work = Join-Path $env:TEMP ('LAWindows-winget-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    try {
        $files = @(
            @{ Name = 'DesktopAppInstaller_Dependencies.zip'; Sum = 'DesktopAppInstaller_Dependencies.txt'; Label = 'thư viện đi kèm winget' },
            @{ Name = 'Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle'; Sum = 'Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.txt'; Label = 'winget (App Installer)' }
        )
        foreach ($f in $files) {
            $sumFile = Join-Path $work $f.Sum
            Invoke-TWDownload ($base + $f.Sum) $sumFile $f.Sum
            $expect = ([IO.File]::ReadAllText($sumFile) -replace '[^0-9A-Fa-f]', '').ToUpperInvariant()
            $file = Join-Path $work $f.Name
            Invoke-TWDownload ($base + $f.Name) $file $f.Label
            if ($expect.Length -ne 64 -or $expect -ne (Get-TWFileSha256 $file)) { throw "$($f.Name) tải về không khớp mã SHA-256 – đã hủy." }
        }
        Set-TWProgress 'Đang cài thư viện đi kèm…'
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $deps = @()
        $za = [IO.Compression.ZipFile]::OpenRead((Join-Path $work $files[0].Name))
        try {
            foreach ($e in $za.Entries) {
                if ($e.FullName -notmatch "^$arch/[^/]+\.(appx|msix)$") { continue }
                $out = Join-Path $work $e.Name
                [IO.Compression.ZipFileExtensions]::ExtractToFile($e, $out, $true); $deps += $out
            }
        } finally { $za.Dispose() }
        # Thu vien da co ban moi hon thi Windows bao loi – bo qua
        foreach ($d in $deps) {
            try { Add-AppxPackage -Path $d -ErrorAction Stop; Write-TWLog "Đã cài $(Split-Path -Leaf $d)" }
            catch { Write-TWLog "$(Split-Path -Leaf $d): $($_.Exception.Message.Split("`n")[0])" }
        }
        Set-TWProgress 'Đang cài winget (App Installer)…'
        $res = @(Invoke-TWBackground -Status 'Đang cài winget (App Installer)…' -Arguments @((Join-Path $work $files[1].Name), $deps) -Script {
            $ProgressPreference = 'SilentlyContinue'
            try { Add-AppxPackage -Path $args[0] -DependencyPath $args[1] -ForceApplicationShutdown -ErrorAction Stop; 'ok' } catch { $_.Exception.Message }
        })
        if ($res -notcontains 'ok') { throw $(if ($res) { [string]$res[-1] } else { 'Đã dừng' }) }
        Write-TWLog 'Đã cài winget (App Installer)' 'OK'
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
    # Loi tat winget.exe co the can vai giay moi xuat hien
    for ($i = 0; $i -lt 20; $i++) { if (Get-TWWingetPath -Refresh) { break }; Start-Sleep -Milliseconds 500; Invoke-TWPump }
    $w = Get-TWWingetPath -Refresh
    if (-not $w) { throw 'Đã cài App Installer nhưng chưa thấy winget. Hãy đăng xuất rồi đăng nhập lại Windows và thử lại.' }
    return $w
}

# Danh dau goi da cai bang cach so ten voi danh sach ung dung trong registry/Store (nhanh, khong can goi winget).
function Test-TWCatalogInstalled($Entry, $InstalledApps) {
    foreach ($a in $InstalledApps) {
        if ($a.Name -like $Entry.match) { return $true }
        if ($a.Kind -eq 'Store' -and $a.PackageName -like ($Entry.match -replace '\s', '*')) { return $true }
    }
    return $false
}

$script:TWWingetCodes = @{}
$script:TWWingetCodes[[int]0] = 'Đã cài xong'
$script:TWWingetCodes[[int]-1978335189] = 'Đã có bản mới nhất'          # 0x8A15002B UPDATE_NOT_APPLICABLE
$script:TWWingetCodes[[int]-1978335135] = 'Đã cài từ trước'             # 0x8A150061 PACKAGE_ALREADY_INSTALLED
$script:TWWingetCodes[[int]-1978335212] = 'Không tìm thấy gói'          # 0x8A150014 NO_APPLICATIONS_FOUND
$script:TWWingetCodes[[int]-1978334967] = 'Đã cài – cần khởi động lại' # 0x8A150109 REBOOT_REQUIRED_TO_FINISH
$script:TWWingetCodes[[int]-1978334966] = 'Chưa cài – khởi động lại máy rồi cài lại' # 0x8A15010A REBOOT_REQUIRED_FOR_INSTALL
$script:TWWingetCodes[[int]-1978335215] = 'Gói không hỗ trợ máy này'   # 0x8A150011 NO_APPLICABLE_INSTALLER

function Install-TWWingetPackage {
    param([string]$Id, [ValidateSet('install', 'upgrade')][string]$Verb = 'install', [switch]$Force)
    $winget = Get-TWWingetPath
    if (-not $winget) { return [pscustomobject]@{ Success = $false; Code = $null; Message = 'Máy chưa có winget' } }
    $safe = $Id -replace '[^\w\.\-]', '_'
    $out = Join-Path $script:TWDataDir ("logs\winget_{0:yyyyMMdd_HHmmss}_{1}.log" -f (Get-Date), $safe)
    $argStr = "$Verb --id $Id --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity"
    if ($Force) { $argStr += ' --force' }   # cai lai de len ban dang co
    Write-TWLog "winget $argStr"
    try {
        $p = Start-Process -FilePath $winget -ArgumentList $argStr -PassThru -WindowStyle Hidden -RedirectStandardOutput $out -ErrorAction Stop
        $null = $p.Handle   # PowerShell 5.1: phai giu handle thi moi doc duoc ExitCode khi tien trinh ket thuc
        while (-not $p.HasExited) {
            if ($script:TWCancel) { Write-TWLog "Người dùng dừng – winget vẫn chạy nốt gói $Id" 'WARN'; break }
            Start-Sleep -Milliseconds 150; Invoke-TWPump
        }
        if (-not $p.HasExited) { return [pscustomobject]@{ Success = $false; Code = $null; Message = 'Đã dừng chờ' } }
        $p.WaitForExit()
        $code = $p.ExitCode
        if ($null -eq $code) {
            Write-TWLog "$($Id): không đọc được mã kết quả của winget – xem $(Split-Path -Leaf $out)" 'WARN'
            return [pscustomobject]@{ Success = $false; Code = $null; Message = "Không rõ kết quả – xem nhật ký $(Split-Path -Leaf $out)" }
        }
        $code = [int]$code
        $msg = if ($Verb -eq 'upgrade' -and $code -eq 0) { 'Đã cập nhật' } elseif ($script:TWWingetCodes.ContainsKey($code)) { $script:TWWingetCodes[$code] } else { ('Lỗi (mã 0x{0:X8}) – xem {1}' -f $code, (Split-Path -Leaf $out)) }
        $ok = $code -in @(0, -1978335189, -1978335135, -1978334967)
        Write-TWLog "$($Id): $msg" ($(if ($ok) { 'OK' } else { 'ERROR' }))
        return [pscustomobject]@{ Success = $ok; Code = $code; Message = $msg }
    } catch {
        Write-TWLog "Không chạy được winget cho $($Id): $($_.Exception.Message)" 'ERROR'
        return [pscustomobject]@{ Success = $false; Code = $null; Message = $_.Exception.Message }
    }
}
