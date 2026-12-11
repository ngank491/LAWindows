# LAWindows - Du an lap trinh cu: tim thu muc build / thu vien (node_modules, target, .venv, bin/obj...)
# cua nhung du an lau khong dung. Xoa di thi lan sau mo du an chi can cai / build lai.

$script:TWStaleProjectDays = 30

# Tra ve danh sach thu muc build kem dung luong, sap xep lon truoc.
function Find-TWProjectArtifacts {
    param([string]$Root, [string[]]$SkipPaths = @(), [long]$MinBytes = 0)
    $job = New-Object LAWindows.ProjectScanJob
    $job.Root = $Root
    $job.SkipPrefixes = [string[]]@(ConvertTo-TWSkipPrefixes $SkipPaths | Where-Object { $_ })
    Wait-TWJob $job { param($j) Set-TWProgress ("Đang tìm dự án: {0:N0} thư mục – {1}" -f $j.Processed, $j.Current) }
    $hits = @($job.Hits)
    if (-not $hits.Count) { return @() }

    $size = New-Object LAWindows.SizeJob
    $size.Paths = [string[]]@($hits | ForEach-Object { $_.Artifact })
    if (Test-TWPathOnSsd $Root) { $size.Workers = [Math]::Min(4, [Environment]::ProcessorCount) }
    Wait-TWJob $size { param($j) Set-TWProgress ("Đang tính dung lượng ({0}/{1})" -f ($j.Index + 1), $j.Paths.Length) $j.Percent }

    $out = for ($i = 0; $i -lt $hits.Count; $i++) {
        $h = $hits[$i]
        if ($size.Bytes[$i] -lt $MinBytes) { continue }
        [pscustomobject]@{
            FullName = $h.Artifact; Name = [IO.Path]::GetFileName($h.Artifact); Project = $h.Project; Kind = $h.Kind
            LastWriteTime = $h.LastActivity; IdleDays = $h.IdleDays; Bytes = [long]$size.Bytes[$i]; Files = [long]$size.Counts[$i]
            Stale = ($h.IdleDays -ge $script:TWStaleProjectDays)
        }
    }
    return @($out | Sort-Object Bytes -Descending)
}

function Format-TWIdleDays([int]$Days) {
    if ($Days -lt 1) { return 'hôm nay' }
    if ($Days -lt 60) { return "$Days ngày trước" }
    return "$([int]($Days / 30)) tháng trước"
}
