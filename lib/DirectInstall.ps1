# LAWindows - Cai phan mem KHONG can winget (Windows 10 cu hon 1809, may khong cai duoc App Installer).
# Doc manifest chinh thuc trong kho microsoft/winget-pkgs tren GitHub (cung du lieu winget dung): link tai, ma SHA-256,
# loai bo cai va tham so cai im lang. Tu lui ve ban cu hon neu ban moi doi Windows moi hon (MinimumOSVersion).

# ---------- YAML toi gian (du cho manifest winget: map, danh sach, chuoi) ----------
function ConvertFrom-TWSimpleYaml([string]$Text) {
    $lines = New-Object System.Collections.Generic.List[object]
    foreach ($raw in ($Text -split "`r?`n")) {
        if ($raw -match '^\s*(#.*)?$') { continue }
        $ind = $raw.Length - $raw.TrimStart(' ').Length
        $lines.Add([pscustomobject]@{ Indent = $ind; Text = $raw.Trim() })
    }
    $script:TWYamlLines = $lines; $script:TWYamlPos = 0
    if (-not $lines.Count) { return $null }
    return (Read-TWYamlBlock $lines[0].Indent)
}
function ConvertFrom-TWYamlScalar([string]$v) {
    $v = $v.Trim()
    if ($v -match '^"(.*)"$') { return ($Matches[1] -replace '\\"', '"' -replace '\\\\', '\') }
    if ($v -match "^'(.*)'$") { return ($Matches[1] -replace "''", "'") }
    $v = $v -replace '\s+#.*$', ''
    if ($v -match '^\[(.*)\]$') { return @($Matches[1] -split ',' | ForEach-Object { ConvertFrom-TWYamlScalar $_ } | Where-Object { $_ -ne '' }) }
    return $v
}
function Read-TWYamlBlock([int]$Indent) {
    $L = $script:TWYamlLines
    if ($script:TWYamlPos -ge $L.Count) { return $null }
    if ($L[$script:TWYamlPos].Text.StartsWith('-')) {
        $list = New-Object System.Collections.Generic.List[object]
        while ($script:TWYamlPos -lt $L.Count -and $L[$script:TWYamlPos].Indent -eq $Indent -and $L[$script:TWYamlPos].Text.StartsWith('-')) {
            $rest = $L[$script:TWYamlPos].Text.Substring(1).TrimStart()
            if ($rest -match '^[^"''\s][^:]*:(\s|$)') {
                # "- Key: value" -> map bat dau o cot Indent+2
                $L[$script:TWYamlPos] = [pscustomobject]@{ Indent = $Indent + 2; Text = $rest }
                $list.Add((Read-TWYamlBlock ($Indent + 2)))
            } else { $list.Add((ConvertFrom-TWYamlScalar $rest)); $script:TWYamlPos++ }
        }
        return , $list.ToArray()
    }
    $map = [ordered]@{}
    while ($script:TWYamlPos -lt $L.Count -and $L[$script:TWYamlPos].Indent -eq $Indent -and -not $L[$script:TWYamlPos].Text.StartsWith('-')) {
        $t = $L[$script:TWYamlPos].Text
        $i = $t.IndexOf(':'); if ($i -lt 0) { $script:TWYamlPos++; continue }
        $k = $t.Substring(0, $i).Trim(); $v = $t.Substring($i + 1).Trim()
        $script:TWYamlPos++
        if ($v -match '^[|>][-+]?$') {
            $buf = @(); while ($script:TWYamlPos -lt $L.Count -and $L[$script:TWYamlPos].Indent -gt $Indent) { $buf += $L[$script:TWYamlPos].Text; $script:TWYamlPos++ }
            $map[$k] = $buf -join "`n"
        } elseif ($v -ne '') { $map[$k] = ConvertFrom-TWYamlScalar $v }
        elseif ($script:TWYamlPos -lt $L.Count) {
            $n = $L[$script:TWYamlPos]
            if ($n.Indent -gt $Indent -or ($n.Indent -eq $Indent -and $n.Text.StartsWith('-'))) { $map[$k] = Read-TWYamlBlock $n.Indent } else { $map[$k] = $null }
        } else { $map[$k] = $null }
    }
    return [pscustomobject]$map
}

# ---------- Tai / doc tu mang ----------
function Get-TWHttpText([string]$Url, [string]$Accept = '*/*') {
    $job = New-Object LAWindows.HttpJob
    $job.Url = $Url; $job.Accept = $Accept; $job.TimeoutMs = 30000
    Wait-TWJob $job { }
    if ($job.Error) { throw $job.Error }
    return $job.Text
}
function Compare-TWVersionKey([string]$V) {
    # Khoa sap xep: tung doan so dem 10 chu so
    return (($V -split '[.\-+_ ]' | ForEach-Object { if ($_ -match '^\d+$') { $_.PadLeft(10, '0') } else { $_.PadRight(10, ' ') } }) -join '.')
}
function Get-TWManifestPath([string]$Id) {
    return ('manifests/' + $Id.Substring(0, 1).ToLowerInvariant() + '/' + (($Id -split '\.' | ForEach-Object { [Uri]::EscapeDataString($_) }) -join '/'))
}
function Get-TWManifestVersions([string]$Id) {
    $url = 'https://api.github.com/repos/microsoft/winget-pkgs/contents/' + (Get-TWManifestPath $Id)
    try { $json = Get-TWHttpText $url 'application/vnd.github+json' }
    catch {
        if ("$_" -match '403|429|rate') { throw 'GitHub tạm giới hạn lượt tra cứu (60 lượt/giờ) – thử lại sau ít phút.' }
        if ("$_" -match '404') { throw "Không tìm thấy gói $Id trong kho winget." }
        throw
    }
    # PowerShell 5.1: ConvertFrom-Json tra mang JSON thanh MOT doi tuong – phai duyet bang foreach
    $items = ConvertFrom-Json $json
    $names = foreach ($it in $items) { if ($it.type -eq 'dir' -and [string]$it.name -match '^\d') { [string]$it.name } }
    return @($names | Sort-Object { Compare-TWVersionKey $_ } -Descending)
}
function Get-TWInstallerManifest([string]$Id, [string]$Version) {
    $base = 'https://raw.githubusercontent.com/microsoft/winget-pkgs/master/' + (Get-TWManifestPath $Id) + '/' + [Uri]::EscapeDataString($Version) + '/'
    foreach ($f in "$Id.installer.yaml", "$Id.yaml") {
        try { $t = Get-TWHttpText ($base + [Uri]::EscapeDataString($f)); if ($t) { return (ConvertFrom-TWSimpleYaml $t) } } catch {}
    }
    return $null
}

# ---------- Chon bo cai phu hop may nay ----------
$script:TWDirectTypes = 'msi', 'wix', 'burn', 'nullsoft', 'inno', 'exe', 'portable', 'zip', 'msix', 'appx'
function Get-TWOsArch { if ([Environment]::Is64BitOperatingSystem) { if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64') { 'arm64' } else { 'x64' } } else { 'x86' } }
function Select-TWInstaller($Manifest, [version]$OsVersion = [Environment]::OSVersion.Version) {
    if (-not $Manifest -or -not $Manifest.Installers) { return $null }
    $arch = Get-TWOsArch
    $archRank = @{ x64 = @{ x64 = 0; x86 = 1; neutral = 2 }; x86 = @{ x86 = 0; neutral = 1 }; arm64 = @{ arm64 = 0; x64 = 1; x86 = 2; neutral = 3 } }[$arch]
    $best = $null; $bestScore = [int]::MaxValue
    foreach ($i in @($Manifest.Installers)) {
        $type = [string]$(if ($i.InstallerType) { $i.InstallerType } else { $Manifest.InstallerType })
        $nested = [string]$(if ($i.NestedInstallerType) { $i.NestedInstallerType } else { $Manifest.NestedInstallerType })
        if ($type -notin $script:TWDirectTypes) { continue }
        if ($type -eq 'zip' -and $nested -notin 'msi', 'wix', 'burn', 'nullsoft', 'inno', 'exe', 'portable') { continue }
        $a = [string]$i.Architecture; if (-not $archRank.ContainsKey($a)) { continue }
        $min = [string]$(if ($i.MinimumOSVersion) { $i.MinimumOSVersion } else { $Manifest.MinimumOSVersion })
        if ($min) { try { if ([version]$min -gt $OsVersion) { continue } } catch {} }
        $scope = [string]$(if ($i.Scope) { $i.Scope } else { $Manifest.Scope })
        $loc = [string]$(if ($i.InstallerLocale) { $i.InstallerLocale } else { $Manifest.InstallerLocale })
        $score = $archRank[$a] * 100 + $(if ($scope -eq 'machine') { 0 } elseif (-not $scope) { 10 } else { 20 }) + $(if ($loc -eq 'vi-VN' -or $loc -eq 'vi') { 0 } elseif (-not $loc -or $loc -like 'en*') { 1 } else { 5 })
        if ($score -lt $bestScore) { $bestScore = $score; $best = $i }
    }
    if (-not $best) { return $null }
    $sw = @{}
    foreach ($src in @($Manifest.InstallerSwitches, $best.InstallerSwitches)) { if ($src) { foreach ($p in $src.PSObject.Properties) { $sw[$p.Name] = [string]$p.Value } } }
    $codes = @(@($Manifest.InstallerSuccessCodes) + @($best.InstallerSuccessCodes) | Where-Object { $null -ne $_ -and "$_" -match '^-?\d+$' } | ForEach-Object { [long]$_ })
    $files = @($(if ($best.NestedInstallerFiles) { $best.NestedInstallerFiles } else { $Manifest.NestedInstallerFiles }) | Where-Object { $_ })
    return [pscustomobject]@{
        Url = [string]$best.InstallerUrl; Sha256 = ([string]$best.InstallerSha256).ToUpperInvariant(); Arch = [string]$best.Architecture
        Type = [string]$(if ($best.InstallerType) { $best.InstallerType } else { $Manifest.InstallerType })
        Nested = [string]$(if ($best.NestedInstallerType) { $best.NestedInstallerType } else { $Manifest.NestedInstallerType })
        NestedFiles = $files; Switches = $sw; SuccessCodes = $codes; Version = [string]$Manifest.PackageVersion
    }
}
# Tham so cai im lang theo loai bo cai (giong winget)
function Get-TWSilentArgs([string]$Type, [hashtable]$Switches, [string]$File) {
    $sil = if ($Switches.Silent) { $Switches.Silent } else {
        switch ($Type) { 'nullsoft' { '/S' } 'inno' { '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-' } 'burn' { '/quiet /norestart' } { $_ -in 'msi', 'wix' } { '/quiet /norestart' } default { '' } }
    }
    $a = (@($sil, $Switches.Custom) | Where-Object { $_ }) -join ' '
    if ($Type -in 'msi', 'wix') { return @{ Exe = (Join-Path $env:WINDIR 'System32\msiexec.exe'); Args = "/i `"$File`" $a ALLUSERS=1" } }
    return @{ Exe = $File; Args = $a }
}
function Invoke-TWInstallerProcess([string]$Exe, [string]$Arguments) {
    Write-TWLog "Chạy: $(Split-Path -Leaf $Exe) $Arguments"
    $p = Start-Process -FilePath $Exe -ArgumentList $Arguments -PassThru -WindowStyle Hidden -ErrorAction Stop
    $null = $p.Handle
    while (-not $p.HasExited) { if ($script:TWCancel) { Write-TWLog 'Người dùng dừng – bộ cài vẫn chạy nốt' 'WARN'; return $null }; Start-Sleep -Milliseconds 150; Invoke-TWPump }
    $p.WaitForExit(); return [int]$p.ExitCode
}
function Get-TWFileSha256Hex([string]$Path) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToUpperInvariant() }

# Ban portable (exe le / zip): chep vao Program Files\LAWindows Apps, tao loi tat Start Menu + Desktop, dang ky muc go cai dat
function Install-TWPortable([string]$Id, [string]$Name, [string]$SourceDir, [string[]]$ExeRelPaths) {
    $dest = Join-Path $env:ProgramFiles ("LAWindows Apps\" + ($Id -replace '[^\w\.\-]', '_'))
    if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction SilentlyContinue }
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Copy-Item -Path (Join-Path $SourceDir '*') -Destination $dest -Recurse -Force -ErrorAction Stop
    $sh = New-Object -ComObject WScript.Shell; $links = @()
    foreach ($rel in $ExeRelPaths) {
        $exe = Join-Path $dest $rel; if (-not (Test-Path -LiteralPath $exe)) { continue }
        $ln = if ($ExeRelPaths.Count -gt 1) { "$Name - $([IO.Path]::GetFileNameWithoutExtension($rel))" } else { $Name }
        foreach ($dir in @((Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs'), [Environment]::GetFolderPath('CommonDesktopDirectory'))) {
            $lnk = Join-Path $dir "$ln.lnk"; $s = $sh.CreateShortcut($lnk); $s.TargetPath = $exe; $s.WorkingDirectory = Split-Path $exe; $s.Save(); $links += $lnk
        }
    }
    $key = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\LAWindows-$($Id -replace '[^\w\.\-]', '_')"
    $rm = "Remove-Item -LiteralPath '$dest' -Recurse -Force -ErrorAction SilentlyContinue; " + (($links | ForEach-Object { "Remove-Item -LiteralPath '$_' -Force -ErrorAction SilentlyContinue" }) -join '; ') + "; Remove-Item -LiteralPath '$key' -Recurse -Force"
    New-Item -Path $key -Force | Out-Null
    $first = @($ExeRelPaths | ForEach-Object { Join-Path $dest $_ } | Where-Object { Test-Path -LiteralPath $_ })[0]
    Set-ItemProperty -Path $key -Name DisplayName -Value $Name
    Set-ItemProperty -Path $key -Name Publisher -Value 'LAWindows (bản portable)'
    Set-ItemProperty -Path $key -Name InstallLocation -Value $dest
    if ($first) { Set-ItemProperty -Path $key -Name DisplayIcon -Value $first }
    Set-ItemProperty -Path $key -Name UninstallString -Value ("powershell.exe -NoProfile -WindowStyle Hidden -Command `"$rm`"")
    Write-TWLog "Đã chép $Name vào $dest" 'OK'
}

# Cai mot goi (cung ket qua voi Install-TWWingetPackage)
function Install-TWDirectPackage([string]$Id, [string]$Name = $Id) {
    $work = Join-Path $env:TEMP ('LAWindows-pkg-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    try {
        Set-TWProgress "Đang tìm bộ cài $Name…"
        $sel = $null
        $vers = @(Get-TWManifestVersions $Id)
        foreach ($v in ($vers | Select-Object -First 8)) {
            $sel = Select-TWInstaller (Get-TWInstallerManifest $Id $v)
            if ($sel) { break }
        }
        if (-not $sel) { throw "Không có bộ cài $Name hỗ trợ Windows này ($([Environment]::OSVersion.Version), $(Get-TWOsArch))." }
        Write-TWLog "$($Name): bản $($sel.Version) $($sel.Arch), bộ cài $($sel.Type)$(if ($sel.Nested) { "/$($sel.Nested)" })"
        $leaf = [IO.Path]::GetFileName(([Uri]$sel.Url).AbsolutePath); if (-not $leaf -or $leaf -notmatch '\.\w{2,5}$') { $leaf = "setup.$(if ($sel.Type -in 'msi', 'wix') { 'msi' } elseif ($sel.Type -eq 'zip') { 'zip' } else { 'exe' })" }
        if ($sel.Type -in 'msi', 'wix' -and $leaf -notmatch '\.msi$') { $leaf += '.msi' }
        $file = Join-Path $work $leaf
        Invoke-TWDownload $sel.Url $file $Name
        if ($sel.Sha256 -and $sel.Sha256 -ne (Get-TWFileSha256Hex $file)) { throw 'File tải về không khớp mã SHA-256 trong kho winget – đã hủy.' }
        Set-TWProgress "Đang cài $Name…"
        $type = $sel.Type; $target = $file
        if ($type -eq 'zip') {
            $x = Join-Path $work 'x'; Add-Type -AssemblyName System.IO.Compression.FileSystem
            [IO.Compression.ZipFile]::ExtractToDirectory($file, $x)
            $rels = @($sel.NestedFiles | ForEach-Object { [string]$_.RelativeFilePath } | Where-Object { $_ })
            if ($sel.Nested -eq 'portable') { Install-TWPortable $Id $Name $x $rels; return [pscustomobject]@{ Success = $true; Code = 0; Message = 'Đã cài (bản portable)' } }
            if (-not $rels) { throw 'Gói zip không ghi rõ file cài đặt bên trong.' }
            $type = $sel.Nested; $target = Join-Path $x $rels[0]
        }
        if ($type -eq 'portable') {
            $x = Join-Path $work 'p'; New-Item -ItemType Directory -Path $x | Out-Null; Copy-Item -LiteralPath $file -Destination $x
            Install-TWPortable $Id $Name $x @($leaf); return [pscustomobject]@{ Success = $true; Code = 0; Message = 'Đã cài (bản portable)' }
        }
        if ($type -in 'msix', 'appx') { Add-AppxPackage -Path $target -ErrorAction Stop; return [pscustomobject]@{ Success = $true; Code = 0; Message = 'Đã cài xong' } }
        if ($type -eq 'exe' -and -not $sel.Switches.Silent -and -not $sel.Switches.SilentWithProgress) { throw 'Bộ cài không hỗ trợ cài im lặng.' }
        if ($type -eq 'exe' -and -not $sel.Switches.Silent) { $sel.Switches.Silent = $sel.Switches.SilentWithProgress }
        $cmd = Get-TWSilentArgs $type $sel.Switches $target
        $code = Invoke-TWInstallerProcess $cmd.Exe $cmd.Args
        if ($null -eq $code) { return [pscustomobject]@{ Success = $false; Code = $null; Message = 'Đã dừng chờ' } }
        $ok = ($code -in @(0, 3010, 1641) + $sel.SuccessCodes)
        $msg = if ($code -in 3010, 1641) { 'Đã cài – cần khởi động lại' } elseif ($code -eq 1638) { 'Đã có bản khác trên máy' } elseif ($ok) { 'Đã cài xong' } else { 'Lỗi (mã {0})' -f $code }
        if ($code -eq 1638) { $ok = $true }
        Write-TWLog "$($Name): $msg" ($(if ($ok) { 'OK' } else { 'ERROR' }))
        return [pscustomobject]@{ Success = $ok; Code = $code; Message = $msg }
    } catch {
        Write-TWLog "$($Name): $($_.Exception.Message)" 'ERROR'
        return [pscustomobject]@{ Success = $false; Code = $null; Message = $_.Exception.Message }
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
