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

# Ung dung Store (WhatsApp, Spotify, Phone Link, Teams...) khong nam trong khoa Run: Windows ghi rieng trong AppModel.
# State: 0 tat, 1 nguoi dung tat, 2 bat, 3 chinh sach tat, 4 chinh sach bat.
$script:TWAppModel = 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel'
function Get-TWStoreStartupItems([string]$Root = $script:TWAppModel) {
    $pkgs = @{}   # ho goi -> khoa cua goi dang cai
    foreach ($k in @(Get-ChildItem -LiteralPath "$Root\Repository\Packages" -ErrorAction SilentlyContinue)) {
        if ($k.PSChildName -match '^(?<n>[^_]+)_[^_]+_[^_]*_[^_]*_(?<h>[^_]+)$') { $pkgs["$($Matches.n)_$($Matches.h)"] = $k }
    }
    foreach ($fam in @(Get-ChildItem -LiteralPath "$Root\SystemAppData" -ErrorAction SilentlyContinue)) {
        $pkg = $pkgs[$fam.PSChildName]
        if (-not $pkg) { continue }   # ung dung da go, Windows con de lai khoa
        $folder = [string]$pkg.GetValue('PackageRootFolder'); $xml = $null
        foreach ($t in @(Get-ChildItem -LiteralPath $fam.PSPath -ErrorAction SilentlyContinue)) {
            $state = $t.GetValue('State')
            if ($state -isnot [int]) { continue }
            if ($null -eq $xml) { $xml = ''; try { $xml = [IO.File]::ReadAllText((Join-Path $folder 'AppxManifest.xml')) } catch {} }
            $tag = [regex]::Match($xml, '<[^<>]*TaskId="' + [regex]::Escape($t.PSChildName) + '"[^<>]*>').Value
            if ($xml -and -not $tag) { continue }   # ban moi cua ung dung khong con muc nay
            $short = ($fam.PSChildName -split '_')[0]
            $name = Resolve-TWPackageString ([Net.WebUtility]::HtmlDecode([regex]::Match($tag, 'DisplayName="([^"]*)"').Groups[1].Value)) $pkg.PSChildName
            if (-not $name) { $name = Resolve-TWPackageString ([string]$pkg.GetValue('DisplayName')) $pkg.PSChildName }
            if (-not $name) { $name = ($short -split '\.')[-1] }
            [pscustomobject]@{
                Name = $name; Command = $short; Source = 'Ứng dụng Store'; Kind = 'Store'; KeyPath = $t.PSPath; Approved = ''
                ValueName = $t.PSChildName; Enabled = ($state -in 2, 4); Broken = $false; FilePath = $folder; Locked = ($state -in 3, 4)
            }
        }
    }
}
# 'ms-resource:Ten' -> chu that; chuoi thuong giu nguyen; khong doc duoc: rong
function Resolve-TWPackageString([string]$Text, [string]$FullName) {
    if ($Text -notmatch '^ms-resource:(.*)$') { return $Text }
    $r = $Matches[1]; $pkg = ($FullName -split '_')[0]
    $uris = if ($r.StartsWith('//')) { , "ms-resource:$r" } elseif ($r.Contains('/')) { "ms-resource://$pkg/$($r.TrimStart('/'))", "ms-resource://$pkg/Resources/$($r.TrimStart('/'))" } else { , "ms-resource://$pkg/Resources/$r" }
    foreach ($u in $uris) { $s = [LAWindows.Native]::IndirectString("@{$FullName`?$u}"); if ($s) { return $s } }
    return ''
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
                if ($f.Extension -eq '.lnk') { try { $target = [LAWindows.Native]::LinkTarget($f.FullName) } catch {} }
                $list.Add([pscustomobject]@{
                    Name = [IO.Path]::GetFileNameWithoutExtension($f.Name); Command = $target; Source = $src.Label; Kind = 'Folder'; KeyPath = $f.FullName
                    Approved = $src.Approved; ValueName = $f.Name; Enabled = (Get-TWApprovedState $src.Approved $f.Name)
                    Broken = ($target -and $target -match '^[a-zA-Z]:\\' -and -not (Test-Path -LiteralPath $target)); FilePath = $target
                })
            }
        }
    }
    try { foreach ($i in @(Get-TWStoreStartupItems)) { $list.Add($i) } } catch { Write-TWLog "Khởi động – ứng dụng Store: $($_.Exception.Message)" 'WARN' }
    return , $list
}

function Set-TWStartupEnabled {
    param($Item, [bool]$Enabled)
    try {
        if ($Item.Kind -eq 'Store') {
            if ($Item.Locked) { throw 'Chính sách của máy đang khóa mục này' }
            Set-ItemProperty -LiteralPath $Item.KeyPath -Name State -Value $(if ($Enabled) { 2 } else { 1 }) -Type DWord -ErrorAction Stop
            if ($Enabled) { Set-ItemProperty -LiteralPath $Item.KeyPath -Name UserEnabledStartupOnce -Value 1 -Type DWord -ErrorAction Stop }
            Write-TWLog ("{0} khởi động cùng Windows: {1}" -f $(if ($Enabled) { 'Bật' } else { 'Tắt' }), $Item.Name) 'OK'
            return $true
        }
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
    if ($Item.Kind -eq 'Store') { return (Set-TWStartupEnabled $Item $false) }   # khong co gi de xoa: chi tat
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
