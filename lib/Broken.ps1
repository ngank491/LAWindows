# LAWindows - Tim loi tat hong, muc App Paths hong, muc go cai dat hong va thu muc Start Menu rong.
# Chi bao "hong" khi chac chan: duong dan tren o cung co dinh (khong phai USB / o mang) va file khong con.

function Test-TWLocalPathMissing([string]$Target) {
    if (-not $Target) { return $false }
    $t = [Environment]::ExpandEnvironmentVariables($Target.Trim().Trim('"'))
    if ($t -notmatch '^[a-zA-Z]:\\') { return $false }       # URL, shell:, \\may-khac\... -> khong ket luan
    try { $drive = New-Object IO.DriveInfo ($t.Substring(0, 1)) } catch { return $false }
    if (-not $drive.IsReady -or $drive.DriveType -ne [IO.DriveType]::Fixed) { return $false }
    return -not (Test-Path -LiteralPath $t)
}

function Get-TWShortcutRoots {
    $sf = [Environment+SpecialFolder]
    return @(
        @{ Path = [Environment]::GetFolderPath($sf::Programs); Recurse = $true; Label = 'Start Menu (bạn)' }
        @{ Path = [Environment]::GetFolderPath($sf::CommonPrograms); Recurse = $true; Label = 'Start Menu (mọi người)' }
        @{ Path = [Environment]::GetFolderPath($sf::DesktopDirectory); Recurse = $false; Label = 'Desktop' }
        @{ Path = [Environment]::GetFolderPath($sf::CommonDesktopDirectory); Recurse = $false; Label = 'Desktop (mọi người)' }
        @{ Path = (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch'); Recurse = $true; Label = 'Thanh tác vụ / Quick Launch' }
    ) | Where-Object { $_.Path -and [IO.Directory]::Exists($_.Path) }
}

function Find-TWBrokenItems {
    param($InstalledApps = @())
    $items = New-Object System.Collections.Generic.List[object]
    $shell = New-Object -ComObject WScript.Shell
    try {
        foreach ($root in (Get-TWShortcutRoots)) {
            Set-TWProgress "Đang kiểm tra lối tắt: $($root.Label)"
            foreach ($f in (Get-TWFilesSafe -Root $root.Path -Pattern '*.lnk' -Recurse $root.Recurse)) {
                $target = $null
                try { $target = $shell.CreateShortcut($f.FullName).TargetPath } catch { continue }
                if (Test-TWLocalPathMissing $target) {
                    $items.Add([pscustomobject]@{ Type = 'Lối tắt'; Name = [IO.Path]::GetFileNameWithoutExtension($f.Name); Path = $f.FullName; Detail = "Trỏ tới file không còn: $target"; Where = $root.Label })
                }
            }
            Invoke-TWPump
        }
    } finally { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($shell) }

    # Thu muc rong trong Start Menu (tru thu muc Startup)
    foreach ($root in (Get-TWShortcutRoots | Where-Object { $_.Recurse -and $_.Label -like 'Start Menu*' })) {
        foreach ($d in @(Get-ChildItem -LiteralPath $root.Path -Directory -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band 'ReparsePoint') })) {
            # Bo qua thu muc mac dinh cua Windows (co desktop.ini de hien ten theo ngon ngu) va thu muc Startup
            if ($d.Name -ieq 'Startup' -or (Test-TWProtectedPath $d.FullName) -or (Test-Path -LiteralPath (Join-Path $d.FullName 'desktop.ini'))) { continue }
            $hasFiles = @(Get-ChildItem -LiteralPath $d.FullName -File -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ine 'desktop.ini' } | Select-Object -First 1).Count -gt 0
            if (-not $hasFiles) { $items.Add([pscustomobject]@{ Type = 'Thư mục rỗng'; Name = $d.Name; Path = $d.FullName; Detail = 'Thư mục trong Start Menu không còn lối tắt nào'; Where = $root.Label }) }
        }
    }

    # App Paths: dang ky ten chuong trinh (vd chay "excel" tu hop Run) tro toi exe khong con
    Set-TWProgress 'Đang kiểm tra App Paths…'
    foreach ($hive in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths') {
        foreach ($k in @(Get-ChildItem -LiteralPath $hive -ErrorAction SilentlyContinue)) {
            $exe = [Environment]::ExpandEnvironmentVariables(([string]$k.GetValue('')).Trim('"'))
            # Muc cua chinh Windows (trong thu muc Windows) de nguyen
            if ($exe -and $exe.StartsWith($env:WINDIR + '\', [StringComparison]::OrdinalIgnoreCase)) { continue }
            if (Test-TWLocalPathMissing $exe) {
                $items.Add([pscustomobject]@{ Type = 'App Paths'; Name = $k.PSChildName; Path = $k.Name; Detail = "Trỏ tới file không còn: $exe"; Where = 'Registry' })
            }
        }
    }

    # Muc go cai dat hong: thieu trinh go VA thu muc cai dat cung khong con
    foreach ($a in $InstalledApps) {
        if ($a.Kind -ne 'Win32' -or -not $a.Orphaned -or $a.FriendlyNote -notlike 'Thiếu trình gỡ*') { continue }
        if ($a.InstallLocation -and (Test-Path -LiteralPath ([Environment]::ExpandEnvironmentVariables($a.InstallLocation.Trim('"'))))) { continue }
        $items.Add([pscustomobject]@{ Type = 'Mục gỡ cài đặt'; Name = $a.Name; Path = $a.RegistryPath; Detail = 'Trình gỡ và thư mục cài đặt đều không còn'; Where = 'Danh sách ứng dụng'; App = $a })
    }
    return @($items | ForEach-Object { $_ })
}

function Remove-TWBrokenItem($Item) {
    switch ($Item.Type) {
        { $_ -in 'Lối tắt', 'Thư mục rỗng' } {
            if (Test-TWProtectedPath $Item.Path) { return $false }
            $ok = Remove-TWToRecycleBin -Path $Item.Path
            if ($ok) { Write-TWLog "Đã chuyển vào Thùng rác: $($Item.Path)" 'OK' }
            return $ok
        }
        'App Paths' {
            $bak = Backup-TWRegistryKey -Path $Item.Path -Label ('apppaths_' + $Item.Name)
            if (-not $bak) { return $false }
            try { Remove-Item -LiteralPath ('Registry::' + $Item.Path) -Recurse -Force -ErrorAction Stop; Write-TWLog "Đã xóa App Paths: $($Item.Path)" 'OK'; return $true }
            catch { Write-TWLog "Không xóa được $($Item.Path): $($_.Exception.Message)" 'ERROR'; return $false }
        }
        'Mục gỡ cài đặt' { return (Remove-TWOrphanEntry $Item.App) }
    }
    return $false
}
