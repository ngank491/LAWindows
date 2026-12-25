# LAWindows - Phan tich dung luong thu muc (chi doc). Tinh toan chay nen bang LAWindows.SizeJob.

# O SSD thi tinh song song nhieu thu muc; o HDD tinh lan luot (nhanh hon vi dau doc khong phai nhay qua lai).
# Tra ve $true (SSD), $false (HDD) hoac $null khi khong biet (may ao, RAID, 'Unspecified', loi).
$script:TWSsdCache = @{}
function Test-TWPathOnSsd([string]$Path) {
    $letter = ([IO.Path]::GetPathRoot($Path)).Substring(0, 1).ToUpperInvariant()
    if ($script:TWSsdCache.ContainsKey($letter)) { return $script:TWSsdCache[$letter] }
    $ssd = $null
    try {
        # Hoi thang lop CIM: nhanh hon Get-Partition / Get-PhysicalDisk ~6 lan (khong phai nap module Storage).
        $ns = 'root/Microsoft/Windows/Storage'
        $part = Get-CimInstance -Namespace $ns -ClassName MSFT_Partition -Filter "DriveLetter='$letter'" -ErrorAction Stop | Select-Object -First 1
        $pd = if ($part) { Get-CimInstance -Namespace $ns -ClassName MSFT_PhysicalDisk -Filter "DeviceId='$($part.DiskNumber)'" -ErrorAction Stop | Select-Object -First 1 }
        if ($pd) {
            switch ([string]$pd.MediaType) { { $_ -in '4', 'SSD' } { $ssd = $true } { $_ -in '3', 'HDD' } { $ssd = $false } }   # so, hoac chu khi module Storage da nap
        }
    } catch {}
    $script:TWSsdCache[$letter] = $ssd
    return $ssd
}

function Get-TWFolderBreakdown {
    param([string]$Path)
    $items = New-Object System.Collections.Generic.List[object]
    $root = New-Object IO.DirectoryInfo $Path
    if (-not $root.Exists) { throw "Không tìm thấy thư mục: $Path" }
    $dirs = @(); try { $dirs = $root.GetDirectories() } catch {}
    $real = @($dirs | Where-Object { -not (Test-TWReparsePoint $_) })
    foreach ($d in @($dirs | Where-Object { Test-TWReparsePoint $_ })) {
        $items.Add([pscustomobject]@{ Name = $d.Name; Path = $d.FullName; Bytes = [long]0; Count = [long]0; IsDir = $false; Note = 'Liên kết (junction) – bỏ qua' })
    }
    $job = New-Object LAWindows.SizeJob
    $job.Paths = [string[]]@($real | ForEach-Object { $_.FullName })
    if (Test-TWPathOnSsd $Path) { $job.Workers = [Math]::Min(4, [Environment]::ProcessorCount) }
    Wait-TWJob $job { param($j) if ($j.Paths.Length) { Set-TWProgress ("Đang tính: {0} ({1}/{2})" -f [IO.Path]::GetFileName($j.Paths[$j.Index]), ($j.Index + 1), $j.Paths.Length) $j.Percent } }
    for ($i = 0; $i -lt $real.Count; $i++) {
        $items.Add([pscustomobject]@{ Name = $real[$i].Name; Path = $real[$i].FullName; Bytes = [long]$job.Bytes[$i]; Count = [long]$job.Counts[$i]; IsDir = $true; Note = '' })
    }
    $files = @(); try { $files = $root.GetFiles() } catch {}
    if ($files.Count -gt 0) {
        $sum = [long]0; foreach ($f in $files) { $sum += $f.Length }
        $items.Add([pscustomobject]@{ Name = '(các file nằm trực tiếp trong thư mục này)'; Path = $root.FullName; Bytes = $sum; Count = [long]$files.Count; IsDir = $false; Note = '' })
    }
    return @($items | Sort-Object Bytes -Descending)
}
