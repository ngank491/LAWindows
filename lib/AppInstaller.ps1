# LAWindows - Cai phan mem hang loat bang winget (kieu WinUtil).

function Get-TWAppCatalog { return @(Import-TWJson 'data\apps.json') }

function Get-TWWingetPath {
    $c = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    # Khi chay quyen admin, alias trong WindowsApps doi khi khong nam trong PATH
    $p = Get-ChildItem -Path "$env:ProgramFiles\WindowsApps\Microsoft.DesktopAppInstaller_*_x64__8wekyb3d8bbwe\winget.exe" -ErrorAction SilentlyContinue |
        Sort-Object FullName -Descending | Select-Object -First 1
    if ($p) { return $p.FullName }
    return $null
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
$script:TWWingetCodes[[int]-1978334966] = 'Đã cài – cần khởi động lại' # 0x8A15010A REBOOT_REQUIRED_FOR_INSTALL
$script:TWWingetCodes[[int]-1978335215] = 'Gói không hỗ trợ máy này'   # 0x8A150011 NO_APPLICABLE_INSTALLER

function Install-TWWingetPackage {
    param([string]$Id, [ValidateSet('install', 'upgrade')][string]$Verb = 'install', [switch]$Force)
    $winget = Get-TWWingetPath
    if (-not $winget) { return [pscustomobject]@{ Success = $false; Code = $null; Message = 'Máy chưa có winget (cài "App Installer" từ Microsoft Store)' } }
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
        $ok = $code -in @(0, -1978335189, -1978335135, -1978334967, -1978334966)
        Write-TWLog "$($Id): $msg" ($(if ($ok) { 'OK' } else { 'ERROR' }))
        return [pscustomobject]@{ Success = $ok; Code = $code; Message = $msg }
    } catch {
        Write-TWLog "Không chạy được winget cho $($Id): $($_.Exception.Message)" 'ERROR'
        return [pscustomobject]@{ Success = $false; Code = $null; Message = $_.Exception.Message }
    }
}
