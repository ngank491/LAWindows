# LAWindows - Sao luu & khoi phuc driver, ho so Wi-Fi (dung cong cu co san: DISM, pnputil, netsh).

function Export-TWDrivers([string]$Dest) {
    if (-not (Test-Path -LiteralPath $Dest)) { New-Item -ItemType Directory -Path $Dest -Force | Out-Null }
    Start-TWConsole 'LAWindows - Sao luu driver' "dism /online /export-driver /destination:`"$Dest`""
}

function Import-TWDrivers([string]$Source) {
    if (-not (Get-ChildItem -LiteralPath $Source -Recurse -Filter *.inf -ErrorAction SilentlyContinue | Select-Object -First 1)) { throw 'Thư mục không có file driver (.inf).' }
    Start-TWConsole 'LAWindows - Khoi phuc driver' "pnputil /add-driver `"$Source\*.inf`" /subdirs /install"
}

# Xuat ho so Wi-Fi kem mat khau (key=clear) de cai lai Windows van vao duoc mang. Tra ve so ho so.
function Export-TWWifiProfiles([string]$Dest) {
    if (-not (Test-Path -LiteralPath $Dest)) { New-Item -ItemType Directory -Path $Dest -Force | Out-Null }
    $start = (Get-Date).AddSeconds(-2)   # dem file vua ghi, ke ca ghi de len ban sao luu truoc
    $out = (& netsh.exe wlan export profile key=clear folder="$Dest") -join ' '
    $n = @(Get-ChildItem -LiteralPath $Dest -Filter *.xml -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -ge $start }).Count
    Write-TWLog "Sao lưu Wi-Fi vào $($Dest): $out"
    return $n
}

function Import-TWWifiProfiles([string]$Source) {
    $files = @(Get-ChildItem -LiteralPath $Source -Filter *.xml -ErrorAction SilentlyContinue)
    if (-not $files) { throw 'Thư mục không có file hồ sơ Wi-Fi (.xml).' }
    $ok = 0
    foreach ($f in $files) {
        $o = (& netsh.exe wlan add profile filename="$($f.FullName)" user=all) -join ' '
        if ($LASTEXITCODE -eq 0) { $ok++ } else { Write-TWLog "Wi-Fi $($f.Name): $o" 'WARN' }
    }
    Write-TWLog "Đã khôi phục $ok/$($files.Count) hồ sơ Wi-Fi" 'OK'
    return $ok
}
