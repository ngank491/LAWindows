# LAWindows - Dang ky / go cai dat.
#   LAWindows-Setup.ps1 -Register             ghi muc LAWindows vao danh sach ung dung (LAWindows.exe /S goi)
#   LAWindows-Setup.ps1 -Uninstall [-Silent]  go LAWindows (Cai dat > Ung dung, winget goi)
# Ma thoat: 0 = xong, 1 = loi, 1602 = nguoi dung huy.
param([switch]$Register, [switch]$Uninstall, [switch]$Silent)
$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
. (Join-Path $dir 'lib\Install.ps1')

function Show-Box([string]$Text, [string]$Buttons, [string]$Icon) {
    Add-Type -AssemblyName System.Windows.Forms
    return [string][Windows.Forms.MessageBox]::Show($Text, 'LAWindows', $Buttons, $Icon)
}
try {
    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$PSCommandPath`"")
        foreach ($s in 'Register', 'Uninstall', 'Silent') { if ($PSBoundParameters[$s]) { $a += "-$s" } }
        try { $p = Start-Process (Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe') -ArgumentList $a -Verb RunAs -WindowStyle Hidden -PassThru -Wait } catch { exit 1602 }
        exit $p.ExitCode
    }
    if ($Register) { Register-TWInstallEntry $dir; exit 0 }
    if (-not $Uninstall) { exit 1 }
    if (-not $Silent) {
        $q = "Gỡ LAWindows khỏi máy?`nBản sao lưu và nhật ký trong %LOCALAPPDATA%\LAWindows được giữ lại.`n`nUninstall LAWindows from this PC?`nBackups and logs in %LOCALAPPDATA%\LAWindows are kept."
        if ((Show-Box $q 'YesNo' 'Question') -ne 'Yes') { exit 1602 }
    }
    Remove-TWInstall -Dir $dir
    if (-not $Silent) { [void](Show-Box "Đã gỡ LAWindows.`nLAWindows has been uninstalled." 'OK' 'Information') }
    exit 0
} catch {
    if ($Silent -or $Register) { [Console]::Error.WriteLine($_.Exception.Message) } else { [void](Show-Box $_.Exception.Message 'OK' 'Error') }
    exit 1
}
