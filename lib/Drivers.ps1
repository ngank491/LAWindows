# LAWindows - Don driver cu trong DriverStore.
# Chi xet driver cua hang thu ba (oemNN.inf). Trong moi nhom cung file .inf goc + cung hang + cung loai,
# giu ban moi nhat va moi ban dang duoc thiet bi su dung; cac ban cu con lai la ung vien xoa.
# Xoa bang "pnputil /delete-driver" KHONG kem /force: Windows tu choi neu driver van dang dung.

function Get-TWDriverPackages {
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator để đọc kho driver.' }
    $data = Invoke-TWBackground -Status 'Đang đọc kho driver (DriverStore)… có thể mất 10–30 giây' -Script {
        $inUse = @(Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue | Where-Object { $_.InfName } | ForEach-Object { $_.InfName.ToLowerInvariant() })
        # Win32_PnPSignedDriver chi liet ke thiet bi dang cam. Thiet bi da rut ra (USB LAN, cap COM...) van
        # giu driver: doc InfPath cua moi thiet bi trong khoa Class de khong danh dau nham la 'cu'.
        $classRoot = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class'
        foreach ($cls in @(Get-ChildItem $classRoot -ErrorAction SilentlyContinue)) {
            foreach ($dev in @(Get-ChildItem $cls.PSPath -ErrorAction SilentlyContinue)) {
                $inf = $null; try { $inf = $dev.GetValue('InfPath') } catch {}
                if ($inf -and $inf -match '^oem\d+\.inf$') { $inUse += $inf.ToLowerInvariant() }
            }
        }
        $drivers = @(Get-WindowsDriver -Online -ErrorAction Stop | ForEach-Object {
            [pscustomobject]@{ Driver = $_.Driver; OriginalFileName = $_.OriginalFileName; ProviderName = $_.ProviderName; ClassName = $_.ClassName; Version = $_.Version; Date = $_.Date }
        })
        [pscustomobject]@{ InUse = $inUse; Drivers = $drivers }
    }
    if (-not $data) { return @() }
    return Select-TWOldDrivers -Drivers $data[0].Drivers -InUse $data[0].InUse
}

function ConvertTo-TWVersion([string]$v) { $r = $null; if ([version]::TryParse(($v -replace '[^\d\.]', ''), [ref]$r)) { return $r }; return [version]'0.0' }

# Tach rieng de kiem thu duoc bang du lieu gia.
function Select-TWOldDrivers {
    param([object[]]$Drivers, [string[]]$InUse)
    $use = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($u in $InUse) { [void]$use.Add($u) }
    $out = New-Object System.Collections.Generic.List[object]
    $groups = $Drivers | Where-Object { $_.Driver -match '^oem\d+\.inf$' } |
        Group-Object { '{0}|{1}|{2}' -f [IO.Path]::GetFileName([string]$_.OriginalFileName).ToLowerInvariant(), $_.ProviderName, $_.ClassName }
    foreach ($g in $groups) {
        $sorted = @($g.Group | Sort-Object @{ Expression = { ConvertTo-TWVersion $_.Version }; Descending = $true }, @{ Expression = { $_.Date }; Descending = $true })
        for ($i = 0; $i -lt $sorted.Count; $i++) {
            $d = $sorted[$i]
            $folder = if ($d.OriginalFileName) { Split-Path -Parent ([string]$d.OriginalFileName) } else { '' }
            $isUsed = $use.Contains([string]$d.Driver)
            $state = if ($isUsed) { 'Đang dùng' } elseif ($i -eq 0) { 'Bản mới nhất' } else { 'Bản cũ – có thể xóa' }
            $out.Add([pscustomobject]@{
                Driver = [string]$d.Driver; Inf = [IO.Path]::GetFileName([string]$d.OriginalFileName); Provider = [string]$d.ProviderName
                Class = [string]$d.ClassName; Version = [string]$d.Version; Date = $d.Date; Folder = $folder
                InUse = $isUsed; Old = (-not $isUsed -and $i -gt 0); State = $state; GroupSize = $sorted.Count
            })
        }
    }
    return @($out | Sort-Object Class, Provider, Inf, @{ Expression = { ConvertTo-TWVersion $_.Version }; Descending = $true })
}

function Remove-TWDriverPackage($Pkg) {
    if (-not $Pkg.Old) { return [pscustomobject]@{ Success = $false; Message = 'Không phải bản cũ – bỏ qua' } }
    if ($Pkg.Driver -notmatch '^oem\d+\.inf$') { return [pscustomobject]@{ Success = $false; Message = 'Tên driver không hợp lệ' } }
    $o = & pnputil.exe /delete-driver $Pkg.Driver 2>&1
    $ok = ($LASTEXITCODE -in 0, 3010)   # 3010: da xoa, can khoi dong lai
    Write-TWLog ("pnputil /delete-driver {0} ({1} {2} {3}): {4}" -f $Pkg.Driver, $Pkg.Provider, $Pkg.Inf, $Pkg.Version, (($o | Out-String).Trim() -replace '\s+', ' ')) ($(if ($ok) { 'OK' } else { 'WARN' }))
    return [pscustomobject]@{ Success = $ok; Message = $(if ($ok) { 'Đã xóa' } else { 'Windows từ chối (có thể đang dùng)' }) }
}
