# LAWindows - Bo don rac (kieu BleachBit: dinh nghia muc don bang du lieu, luon xem truoc truoc khi xoa)

function Get-TWCleanerDefinitions {
    $defs = Import-TWJson 'data\cleaners.json'
    $build = Get-TWWindowsBuild
    return @($defs | Where-Object { -not $_.minBuild -or $build -ge [int]$_.minBuild })
}

# Tra ve danh sach thu muc goc that su ton tai cho mot target (ho tro ky tu * o giua duong dan, vd ho so trinh duyet).
function Resolve-TWCleanerRoots($Target) {
    $expanded = Expand-TWPath $Target.path
    if (-not $expanded) { return @() }
    if ($expanded -match '[\*\?]') {
        $items = @(Get-Item -Path $expanded -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.PSIsContainer -and -not (Test-TWReparsePoint $_) })
        return @($items | ForEach-Object { $_.FullName })
    }
    if ([IO.Directory]::Exists($expanded)) {
        $di = New-Object IO.DirectoryInfo $expanded
        if (Test-TWReparsePoint $di) { return @() }
        return @($di.FullName)
    }
    return @()
}

# Thu muc phien ban cu cua ung dung tu cap nhat (vd CapCut\Apps\9.1.0.3879, Discord\app-1.0.9001, Zalo\Zalo-26.9.10).
# Giu ban moi nhat va moi ban co chuong trinh dang chay tu do; tra ve cac thu muc ban cu.
function Get-TWOldVersionDirs([string]$Parent, [string]$Prefix = '', [string[]]$RunningPaths = $null) {
    if (-not [IO.Directory]::Exists($Parent)) { return @() }
    if ($null -eq $RunningPaths) { $RunningPaths = @(Get-Process -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Path } catch {} } | Where-Object { $_ }) }
    $rx = '^' + [regex]::Escape($Prefix) + '(\d+(\.\d+){1,3})$'
    $vers = foreach ($d in @((New-Object IO.DirectoryInfo $Parent).GetDirectories())) {
        if (Test-TWReparsePoint $d) { continue }
        if ($d.Name -match $rx) { $v = $null; if ([version]::TryParse($Matches[1], [ref]$v)) { [pscustomobject]@{ Path = $d.FullName; Version = $v } } }
    }
    $vers = @($vers | Sort-Object Version -Descending)
    if ($vers.Count -lt 2) { return @() }
    $old = foreach ($x in ($vers | Select-Object -Skip 1)) {
        $inUse = $false
        foreach ($rp in $RunningPaths) { if (Test-TWUnderRoot $rp $x.Path) { $inUse = $true; break } }
        if (-not $inUse) { $x.Path }
    }
    return @($old)
}
function Test-TWUnderRoot([string]$Path, [string]$Root) {
    return $Path -and $Path.StartsWith($Root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)
}

function Get-TWRunningProcesses([string[]]$Names) {
    if (-not $Names) { return @() }
    return @(Get-Process -Name $Names -ErrorAction SilentlyContinue | Select-Object -ExpandProperty ProcessName -Unique)
}

# Quet (chi doc). Ket qua dung de hien thi va de don.
function Invoke-TWCleanerScan {
    param($Cleaner)
    $res = [pscustomobject]@{
        Id = $Cleaner.id; Files = (New-Object System.Collections.Generic.List[string]); Roots = (New-Object System.Collections.Generic.List[object])
        Bytes = [long]0; Count = [long]0; Note = ''; Special = $Cleaner.special; Blocked = $false
    }
    if ($Cleaner.admin -and -not (Test-TWAdmin)) { $res.Note = 'Cần quyền Administrator'; $res.Blocked = $true; return $res }

    if ($Cleaner.special -eq 'RecycleBin') {
        $q = [LAWindows.Native]::QueryRecycleBin()
        $res.Bytes = $q[0]; $res.Count = $q[1]
        return $res
    }

    $job = New-Object LAWindows.CleanScanJob
    $oldVer = $Cleaner.special -eq 'OldVersions'
    $running = if ($oldVer) { @(Get-Process -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Path } catch {} } | Where-Object { $_ }) } else { $null }
    foreach ($t in @($Cleaner.targets)) {
        $roots = if ($oldVer) { Get-TWOldVersionDirs (Expand-TWPath $t.path) ([string]$t.prefix) $running } else { Resolve-TWCleanerRoots $t }
        foreach ($root in $roots) {
            $recurse = if ($null -ne $t.recurse) { [bool]$t.recurse } else { $true }
            if ((Test-TWProtectedPath $root -ForContents) -and $recurse) {
                # Thu muc duoc bao ve chi cho phep lay file o cap dau (vd C:\Windows\MEMORY.DMP)
                Write-TWLog "Bỏ qua thư mục được bảo vệ: $root" 'WARN'; continue
            }
            $pattern = if ($t.pattern) { [string]$t.pattern } else { '*' }
            $age = if ($t.minAgeHours) { [double]$t.minAgeHours } else { 0 }
            $job.AddTarget($root, $pattern, $recurse, $age)
            $res.Roots.Add([pscustomobject]@{ Path = $root; Recurse = $recurse; MinAge = $age; RemoveSelf = $oldVer })
        }
    }
    Wait-TWJob $job { param($j) Set-TWProgress ("Đang quét {0}: {1:N0} file" -f $Cleaner.name, $j.Processed) }
    $res.Files = $job.Files; $res.Bytes = $job.Bytes
    $res.Count = $res.Files.Count
    $running = Get-TWRunningProcesses @($Cleaner.processes)
    if ($running.Count -gt 0) { $res.Note = 'Đang chạy: ' + ($running -join ', ') + ' – hãy đóng trước khi dọn' }
    return $res
}

function Test-TWUnderRoots([string]$Path, $Roots) {
    foreach ($r in $Roots) {
        $rp = $r.Path.TrimEnd('\') + '\'
        if ($Path.StartsWith($rp, [StringComparison]::OrdinalIgnoreCase)) {
            if ($r.Recurse) { return $true }
            # khong de quy: file phai nam truc tiep trong thu muc goc
            if ([IO.Path]::GetDirectoryName($Path).TrimEnd('\') -ieq $r.Path.TrimEnd('\')) { return $true }
        }
    }
    return $false
}

# Xoa thu muc rong ben trong (khong xoa chinh thu muc goc).
function Remove-TWEmptyDirs([string]$Root) { return [LAWindows.FS]::RemoveEmptyDirs($Root) }

# Don dep dua tren ket qua quet. Tra ve so byte da giai phong, so file loi.
# Mot muc loi thi bo qua muc do, khong lam dung ca luot don
function Invoke-TWCleanerClean {
    param($Cleaner, $Scan)
    try { return (Invoke-TWCleanerCleanCore $Cleaner $Scan) }
    catch {
        Write-TWLog "$($Cleaner.name): $($_.Exception.Message) @ $($_.InvocationInfo.ScriptLineNumber)" 'ERROR'
        return [pscustomobject]@{ Freed = [long]0; Deleted = 0; Failed = 0; Skipped = $true; Note = "Lỗi: $($_.Exception.Message)" }
    }
}
function Invoke-TWCleanerCleanCore {
    param($Cleaner, $Scan)
    $out = [pscustomobject]@{ Freed = [long]0; Deleted = 0; Failed = 0; Skipped = $false; Note = '' }
    if ($Scan.Blocked) { $out.Skipped = $true; $out.Note = $Scan.Note; return $out }

    $running = Get-TWRunningProcesses @($Cleaner.processes)
    if ($running.Count -gt 0) {
        $out.Skipped = $true; $out.Note = 'Bỏ qua vì đang chạy: ' + ($running -join ', ')
        Write-TWLog "$($Cleaner.name): $($out.Note)" 'WARN'
        return $out
    }

    if ($Cleaner.special -eq 'RecycleBin') {
        $before = [LAWindows.Native]::QueryRecycleBin()[0]
        [void][LAWindows.Native]::EmptyRecycleBin()
        $after = [LAWindows.Native]::QueryRecycleBin()[0]
        $out.Freed = [Math]::Max([long]0, [long]($before - $after))
        Write-TWLog "Đã dọn Thùng rác: $(Format-TWSize $out.Freed)" 'OK'
        return $out
    }

    if ($Cleaner.special -eq 'DeliveryOptimization' -and (Get-Command Delete-DeliveryOptimizationCache -ErrorAction SilentlyContinue)) {
        try {
            Delete-DeliveryOptimizationCache -Force -ErrorAction Stop
            $out.Freed = $Scan.Bytes
            Write-TWLog "Đã dọn Delivery Optimization: $(Format-TWSize $out.Freed)" 'OK'
            return $out
        } catch { Write-TWLog "Delete-DeliveryOptimizationCache lỗi, chuyển sang xóa file: $($_.Exception.Message)" 'WARN' }
    }

    # Phien ban cu cua ung dung vua duoc mo sau khi quet: bo ca thu muc do
    if ($Cleaner.special -eq 'OldVersions') {
        $paths = @(Get-Process -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Path } catch {} } | Where-Object { $_ })
        foreach ($rt in $Scan.Roots.ToArray()) {   # khong dung @(): PowerShell 5.1 bao 'Argument types do not match' voi List[object]
            if (-not @($paths | Where-Object { Test-TWUnderRoot $_ $rt.Path }).Count) { continue }
            Write-TWLog "Bỏ qua vì đang chạy: $($rt.Path)" 'WARN'
            [void]$Scan.Roots.Remove($rt)
            $keep = New-Object System.Collections.Generic.List[string]
            foreach ($f in $Scan.Files) { if (-not (Test-TWUnderRoot $f $rt.Path)) { $keep.Add($f) } }
            $Scan.Files = $keep
        }
    }

    # Tam dung dich vu neu can (vd Windows Update), nho trang thai de bat lai
    $stopped = @()
    foreach ($svcName in @($Cleaner.services)) {
        if (-not $svcName -or -not $Scan.Files.Count) { continue }   # khong co file de xoa: khoi dung dich vu (mat ~4 giay)
        $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
        if ($svc -and $svc.Status -eq 'Running') {
            try { Stop-Service -Name $svcName -Force -ErrorAction Stop; $stopped += $svcName; Write-TWLog "Tạm dừng dịch vụ $svcName" } catch { Write-TWLog "Không dừng được dịch vụ $svcName" 'WARN' }
        }
    }

    try {
        $job = New-Object LAWindows.DeleteJob
        $job.Files = $Scan.Files
        foreach ($r in $Scan.Roots) {
            # Thu muc rong chi bi xoa khi du cu (it nhat 1 gio) de khong pha trinh cai dat dang chay
            $dirAge = [Math]::Max(1.0, [double]$(if ($r.MinAge) { $r.MinAge } else { 0 }))
            $job.AddRoot($r.Path, [bool]$r.Recurse, $dirAge, [bool]$r.RemoveSelf)
        }
        Wait-TWJob $job { param($j) Set-TWProgress ("Đang dọn {0}: {1:N0}/{2:N0} file" -f $Cleaner.name, $j.Processed, $j.Total) $j.Percent }
        $out.Freed = $job.Freed; $out.Deleted = $job.Deleted; $out.Failed = $job.Failed
        if ($job.OutsideRoots) { Write-TWLog "$($Cleaner.name): bỏ qua $($job.OutsideRoots) file nằm ngoài thư mục được quét" 'WARN' }
    } finally {
        foreach ($svcName in $stopped) {
            try { Start-Service -Name $svcName -ErrorAction Stop; Write-TWLog "Đã bật lại dịch vụ $svcName" } catch { Write-TWLog "Không bật lại được dịch vụ $svcName" 'WARN' }
        }
    }
    if ($out.Failed -gt 0) { $out.Note = "$($out.Failed) file đang được dùng nên bỏ qua" }
    if ($out.Deleted -or $out.Failed) { Write-TWLog ("{0}: xóa {1} file, giải phóng {2}, bỏ qua {3}" -f $Cleaner.name, $out.Deleted, (Format-TWSize $out.Freed), $out.Failed) 'OK' }   # muc sach san thi khong ghi, nhat ky de doc hon
    return $out
}
