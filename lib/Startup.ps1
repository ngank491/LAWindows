# LAWindows - Quan ly chuong trinh khoi dong cung Windows.
# Bat/tat dung co che cua Task Manager (khoa StartupApproved) nen hoan toan dao nguoc duoc.

$script:TWStartupSources = @(
    @{ Kind = 'Run'; Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'; Approved = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'; Label = 'Registry (người dùng)' },
    @{ Kind = 'Run'; Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'; Approved = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'; Label = 'Registry (máy)' },
    @{ Kind = 'Run'; Path = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run'; Approved = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32'; Label = 'Registry (máy, 32-bit)' },
    @{ Kind = 'Folder'; Path = [Environment]::GetFolderPath('Startup'); Approved = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder'; Label = 'Thư mục Startup (người dùng)' },
    @{ Kind = 'Folder'; Path = [Environment]::GetFolderPath('CommonStartup'); Approved = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder'; Label = 'Thư mục Startup (máy)' }
)

function Get-TWApprovedState([string]$ApprovedKey, [string]$ValueName) {
    try {
        $k = Get-Item -Path $ApprovedKey -ErrorAction Stop
        $v = $k.GetValue($ValueName)
        if ($v -is [byte[]] -and $v.Length -gt 0) { return (($v[0] -band 1) -eq 0) }
    } catch {}
    return $true
}

function Get-TWStartupItems {
    $list = New-Object System.Collections.Generic.List[object]
    foreach ($src in $script:TWStartupSources) {
        if ($src.Kind -eq 'Run') {
            $key = Get-Item -Path $src.Path -ErrorAction SilentlyContinue
            if (-not $key) { continue }
            foreach ($vn in $key.GetValueNames()) {
                if (-not $vn) { continue }
                $cmd = [string]$key.GetValue($vn)
                $exe = Expand-TWPath ((Split-TWCommandLine $cmd)[0])
                $exists = $exe -and (Test-Path -LiteralPath $exe)
                $list.Add([pscustomobject]@{
                    Name = $vn; Command = $cmd; Source = $src.Label; Kind = 'Run'; KeyPath = $src.Path; Approved = $src.Approved
                    ValueName = $vn; Enabled = (Get-TWApprovedState $src.Approved $vn); Broken = (-not $exists -and $exe -match '^[a-zA-Z]:\\')
                    FilePath = $exe
                })
            }
        } else {
            if (-not $src.Path -or -not (Test-Path -LiteralPath $src.Path)) { continue }
            foreach ($f in @(Get-ChildItem -LiteralPath $src.Path -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' })) {
                $target = $f.FullName
                if ($f.Extension -eq '.lnk') { try { $sh = New-Object -ComObject WScript.Shell; $target = $sh.CreateShortcut($f.FullName).TargetPath } catch {} }
                $list.Add([pscustomobject]@{
                    Name = [IO.Path]::GetFileNameWithoutExtension($f.Name); Command = $target; Source = $src.Label; Kind = 'Folder'; KeyPath = $f.FullName
                    Approved = $src.Approved; ValueName = $f.Name; Enabled = (Get-TWApprovedState $src.Approved $f.Name)
                    Broken = ($target -and $target -match '^[a-zA-Z]:\\' -and -not (Test-Path -LiteralPath $target)); FilePath = $target
                })
            }
        }
    }
    return , $list
}

function Set-TWStartupEnabled {
    param($Item, [bool]$Enabled)
    try {
        if (-not (Test-Path -Path $Item.Approved)) { New-Item -Path $Item.Approved -Force | Out-Null }
        $bytes = New-Object byte[] 12
        if ($Enabled) { $bytes[0] = 2 } else {
            $bytes[0] = 3
            $ft = [BitConverter]::GetBytes((Get-Date).ToFileTime())
            [Array]::Copy($ft, 0, $bytes, 4, 8)
        }
        Set-ItemProperty -Path $Item.Approved -Name $Item.ValueName -Value $bytes -Type Binary -ErrorAction Stop
        Write-TWLog ("{0} khởi động cùng Windows: {1}" -f $(if ($Enabled) { 'Bật' } else { 'Tắt' }), $Item.Name) 'OK'
        return $true
    } catch {
        Write-TWLog "Không đổi được trạng thái khởi động của $($Item.Name): $($_.Exception.Message)" 'ERROR'
        return $false
    }
}

function Remove-TWStartupItem($Item) {
    try {
        if ($Item.Kind -eq 'Run') {
            if (-not (Backup-TWRegistryKey -Path $Item.KeyPath -Label ('run_' + $Item.Name))) { throw 'Không sao lưu được nên không xóa' }
            Remove-ItemProperty -Path $Item.KeyPath -Name $Item.ValueName -ErrorAction Stop
        } else {
            if (-not (Remove-TWToRecycleBin $Item.KeyPath)) { throw 'Không chuyển được vào Thùng rác' }
        }
        Remove-ItemProperty -Path $Item.Approved -Name $Item.ValueName -ErrorAction SilentlyContinue
        Write-TWLog "Đã xóa mục khởi động: $($Item.Name)" 'OK'
        return $true
    } catch {
        Write-TWLog "Không xóa được mục khởi động $($Item.Name): $($_.Exception.Message)" 'ERROR'
        return $false
    }
}
