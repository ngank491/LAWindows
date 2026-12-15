# LAWindows - Tien ich may in: quyen thu muc Spooler, chia se may in, cong Local Port, credential, mo cong cu cua Windows.

$script:TWVirtualPrinters = 'Microsoft Print to PDF|Microsoft XPS|OneNote|Fax|Send To|Adobe PDF|Foxit|PDF24|CutePDF|AnyDesk|Snagit'

# Tra quyen mac dinh cua thu muc hang doi in (SYSTEM, Administrators, CREATOR OWNER toan quyen; Users chi tao file) roi chay lai Spooler.
# Dung khi phan mem "don dep" hay virus lam hong quyen, Spooler bao loi hoac lenh in bi treo ngay.
function Reset-TWSpoolPermissions {
    $dir = Join-Path $env:WINDIR 'System32\spool\PRINTERS'
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $out = @()
    $out += Invoke-TWFixCmd 'icacls.exe' "`"$dir`" /grant:r *S-1-5-18:(OI)(CI)F *S-1-5-32-544:(OI)(CI)F *S-1-3-0:(OI)(CI)(IO)F *S-1-5-32-545:(CI)(WD,AD) /C"
    [void](Restart-TWSpooler)
    $out += 'Đã chạy lại Print Spooler.'
    foreach ($l in $out) { Write-TWLog "   $l" }
    return $out
}

function Get-TWPhysicalPrinters {
    return @(Get-Printer -ErrorAction SilentlyContinue | Where-Object { $_.Type -eq 'Local' -and $_.Name -notmatch $script:TWVirtualPrinters })
}

# Chia se moi may in that dang cam vao may nay. Tra ve danh sach "ten may in -> ten chia se".
function Enable-TWShareAllPrinters {
    $done = @()
    foreach ($p in (Get-TWPhysicalPrinters)) {
        if ($p.Shared) { $done += "$($p.Name) (đã chia sẻ: $($p.ShareName))"; continue }
        $sn = ($p.Name -replace '[\\/:*?"<>|,;=\[\]]', '' -replace '\s+', ' ').Trim()
        if ($sn.Length -gt 60) { $sn = $sn.Substring(0, 60).Trim() }
        try {
            Set-Printer -Name $p.Name -Shared $true -ShareName $sn -ErrorAction Stop
            Write-TWLog "Đã chia sẻ máy in $($p.Name) với tên $sn" 'OK'
            $done += "$($p.Name) → \\$env:COMPUTERNAME\$sn"
        } catch { Write-TWLog "Không chia sẻ được $($p.Name): $($_.Exception.Message)" 'ERROR'; $done += "$($p.Name): lỗi – $($_.Exception.Message)" }
    }
    return $done
}

# Tao cong Local Port dang \\may\may-in (cach ne loi RPC 0x0000011b / 0x00000709 khi them may in chia se).
function Add-TWLocalPrinterPort([string]$Port) {
    $Port = $Port.Trim()
    if ($Port -notmatch '^\\\\[^\\\s]+\\[^\\]+$') { throw 'Nhập đúng dạng \\TenMay\TenMayIn hoặc \\192.168.1.10\TenMayIn' }
    if (Get-PrinterPort -Name $Port -ErrorAction SilentlyContinue) { Write-TWLog "Cổng $Port đã có sẵn"; return $false }
    Add-PrinterPort -Name $Port -ErrorAction Stop
    Write-TWLog "Đã tạo cổng Local Port $Port" 'OK'
    return $true
}

function Open-TWAddPrinterWizard { Start-Process rundll32.exe 'printui.dll,PrintUIEntry /il' }
function Open-TWPrintManagement {
    if (Test-Path -LiteralPath (Join-Path $env:WINDIR 'System32\printmanagement.msc')) { Start-Process mmc.exe 'printmanagement.msc' }
    else { Start-Process control.exe 'printers' }   # Windows ban Home khong co Print Management
}
function Open-TWPrintServerProperties { Start-Process rundll32.exe 'printui.dll,PrintUIEntry /s /t1' }
function Open-TWCredentialManager { Start-Process control.exe '/name Microsoft.CredentialManager' }
function Open-TWAdvancedSharing { Start-Process control.exe '/name Microsoft.NetworkAndSharingCenter /page Advanced' }

# Luu tai khoan dang nhap may chu (Windows Credential) de may khach vao duoc may in / thu muc chia se.
# Mat khau chi truyen cho cmdkey, khong ghi vao nhat ky.
function Add-TWWindowsCredential([string]$Target, [string]$User, [string]$Password) {
    $Target = $Target.Trim().TrimStart('\').Split('\')[0]
    if (-not $Target -or -not $User) { throw 'Cần nhập tên máy / IP và tên đăng nhập.' }
    $psi = New-Object Diagnostics.ProcessStartInfo 'cmdkey.exe', ("/add:$Target /user:`"$User`" /pass:`"$($Password -replace '"', '\"')`"")
    $psi.UseShellExecute = $false; $psi.CreateNoWindow = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
    $p = [Diagnostics.Process]::Start($psi); [void]$p.StandardOutput.ReadToEnd(); $p.WaitForExit()
    if ($p.ExitCode -ne 0) { throw "cmdkey báo lỗi (mã $($p.ExitCode))" }
    Write-TWLog "Đã lưu thông tin đăng nhập cho $Target (người dùng $User)" 'OK'
    return $Target
}
