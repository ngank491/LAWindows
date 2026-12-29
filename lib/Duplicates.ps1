# LAWindows - Tim file trung lap va file lon (chi doc). Xoa thi dua vao Thung rac.

# File chi nam tren dam may (OneDrive "Files On-Demand"): doc noi dung se kich hoat tai ve, nen bo qua.
$script:TWCloudAttrMask = 0x1000 -bor 0x40000 -bor 0x400000  # Offline | RecallOnOpen | RecallOnDataAccess

function Get-TWDefaultSkipPaths {
    return @($env:WINDIR, $env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData, $env:APPDATA, $env:LOCALAPPDATA,
        "$env:SystemDrive\`$Recycle.Bin", "$env:SystemDrive\System Volume Information", "$env:SystemDrive\Recovery",
        "$env:SystemDrive\`$WinREAgent", "$env:SystemDrive\Windows.old") | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\') }
}

function ConvertTo-TWSkipPrefixes([string[]]$SkipPaths) { return [string[]]@($SkipPaths | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\') + '\' }) }

function Get-TWFilesForScan {
    param([string[]]$Roots, [long]$MinBytes = 0, [string[]]$SkipPaths = @())
    $job = New-Object LAWindows.FileListJob
    $job.Roots = [string[]]@($Roots | Where-Object { [IO.Directory]::Exists($_) -and -not (Test-TWReparsePoint (New-Object IO.DirectoryInfo $_)) })
    $job.SkipPrefixes = ConvertTo-TWSkipPrefixes $SkipPaths
    $job.MinBytes = $MinBytes
    Wait-TWJob $job { param($j) Set-TWProgress ("Đang duyệt ({0:N0} file): {1}" -f $j.Processed, $j.Current) }
    return , $job.Files
}

function Find-TWLargeFiles {
    param([string[]]$Roots, [long]$MinBytes = 100MB, [int]$Top = 500, [string[]]$SkipPaths = @())
    $job = New-Object LAWindows.FileListJob
    $job.Roots = [string[]]@($Roots | Where-Object { [IO.Directory]::Exists($_) })
    $job.SkipPrefixes = ConvertTo-TWSkipPrefixes $SkipPaths
    $job.MinBytes = $MinBytes; $job.Top = $Top
    Wait-TWJob $job { param($j) Set-TWProgress ("Đang duyệt ({0:N0} file lớn): {1}" -f $j.Processed, $j.Current) }
    return @($job.Files | ForEach-Object { $_ })
}

function Get-TWFileHash {
    param([string]$Path, [int]$MaxBytes = 0)
    return [LAWindows.FS]::Sha256($Path, $MaxBytes)
}

# Tra ve danh sach nhom: Hash, Size, Files (FileEntry). Cung kich thuoc -> cung 64KB dau -> cung SHA-256 toan bo.
function Find-TWDuplicates {
    param([string[]]$Roots, [long]$MinBytes = 1MB, [string[]]$SkipPaths = @())
    $job = New-Object LAWindows.DupJob
    $job.Roots = [string[]]@($Roots | Where-Object { [IO.Directory]::Exists($_) })
    $job.SkipPrefixes = ConvertTo-TWSkipPrefixes $SkipPaths
    $job.MinBytes = [Math]::Max([long]1, $MinBytes)
    Wait-TWJob $job {
        param($j)
        switch ($j.Phase) {
            0 { Set-TWProgress ("Đang duyệt ({0:N0} file): {1}" -f $j.Processed, $j.Current) }
            1 { Set-TWProgress ("So sánh nội dung ({0:N0}/{1:N0}): {2}" -f $j.Processed, $j.Total, [IO.Path]::GetFileName($j.Current)) $j.Percent }
            2 { Set-TWProgress ("Đang băm toàn bộ file: {0}" -f [IO.Path]::GetFileName($j.Current)) $j.Percent }
        }
    }
    return @($job.Groups | ForEach-Object { $_ })
}
