# LAWindows - Tu cap nhat tu GitHub Releases.
# Kiem tra ban moi qua API cong khai cua GitHub (khong can dang nhap), tai LAWindows.zip, doi chieu SHA-256
# voi file SHA256SUMS.txt cua cung ban phat hanh, roi thay file chuong trinh va mo lai.

function Get-TWVersion {
    $f = Join-Path $script:TWRoot 'version.txt'
    if (Test-Path -LiteralPath $f) { return ([IO.File]::ReadAllText($f)).Trim() }
    return '0.0.0'
}
function Get-TWUpdateConfig {
    $cfg = [pscustomobject]@{ repo = ''; asset = 'LAWindows.zip' }
    $f = Join-Path $script:TWRoot 'data\update.json'
    if (Test-Path -LiteralPath $f) { try { $cfg = Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json } catch {} }
    return $cfg
}

$script:TWSettingsFile = $null
function Get-TWSettings {
    $f = Join-Path $script:TWDataDir 'settings.json'
    $s = [pscustomobject]@{ autoCheckUpdate = $true; lastUpdateCheck = ''; skipVersion = ''; theme = 'auto' }
    if (Test-Path -LiteralPath $f) {
        try { $j = Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json; foreach ($p in $j.PSObject.Properties) { $s | Add-Member -NotePropertyName $p.Name -NotePropertyValue $p.Value -Force } } catch {}
    }
    return $s
}
function Save-TWSettings($Settings) {
    $f = Join-Path $script:TWDataDir 'settings.json'
    [IO.File]::WriteAllText($f, ($Settings | ConvertTo-Json), (New-Object Text.UTF8Encoding $false))
}

function ConvertTo-TWVersionObj([string]$v) {
    $r = $null
    if ([version]::TryParse(($v.Trim() -replace '^[vV]', '' -replace '[^\d\.].*$', ''), [ref]$r)) { return $r }
    return [version]'0.0'
}

# Bat dau kiem tra (chay nen). Tra ve HttpJob; khi xong dung ConvertFrom-TWReleaseJson de doc ket qua.
function Start-TWUpdateCheck {
    $cfg = Get-TWUpdateConfig
    if (-not $cfg.repo -or $cfg.repo -notmatch '^[\w\.\-]+/[\w\.\-]+$') { throw 'Chưa cấu hình kho GitHub trong data\update.json.' }
    $job = New-Object LAWindows.HttpJob
    $job.Url = "https://api.github.com/repos/$($cfg.repo)/releases/latest"
    $job.TimeoutMs = 20000
    return $job.Start()
}

function ConvertFrom-TWReleaseJson([string]$Json) {
    $cfg = Get-TWUpdateConfig
    $rel = $Json | ConvertFrom-Json
    $latest = [string]$rel.tag_name
    $assets = @($rel.assets)
    $zip = $assets | Where-Object { $_.name -eq $cfg.asset } | Select-Object -First 1
    $sums = $assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
    $exe = $assets | Where-Object { $_.name -eq 'LAWindows.exe' } | Select-Object -First 1
    $cur = Get-TWVersion
    return [pscustomobject]@{
        Current = $cur; Latest = ($latest -replace '^[vV]', ''); Newer = ((ConvertTo-TWVersionObj $latest) -gt (ConvertTo-TWVersionObj $cur))
        Notes = [string]$rel.body; Page = [string]$rel.html_url
        ZipUrl = $(if ($zip) { $zip.browser_download_url }); SumsUrl = $(if ($sums) { $sums.browser_download_url }); ExeUrl = $(if ($exe) { $exe.browser_download_url })
    }
}

function Test-TWUpdate {
    $job = Start-TWUpdateCheck
    Wait-TWJob $job { param($j) Set-TWProgress 'Đang kiểm tra bản mới trên GitHub…' }
    return ConvertFrom-TWReleaseJson $job.Text
}

function Invoke-TWDownload([string]$Url, [string]$OutFile, [string]$Label) {
    $job = New-Object LAWindows.HttpJob
    $job.Url = $Url; $job.OutFile = $OutFile; $job.Accept = 'application/octet-stream'; $job.TimeoutMs = 60000
    Wait-TWJob $job { param($j) Set-TWProgress ('Đang tải {0}: {1}' -f $Label, (Format-TWSize $j.Processed)) $j.Percent }
    if ($script:TWCancel) { throw 'Đã dừng tải.' }
}

function Get-TWFileSha256([string]$Path) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToUpperInvariant() }

function Get-TWExpectedHash([string]$SumsText, [string]$Name) {
    foreach ($line in ($SumsText -split "`r?`n")) {
        if ($line -match '^([0-9a-fA-F]{64})\s+\*?(.+)$' -and $Matches[2].Trim() -eq $Name) { return $Matches[1].ToUpperInvariant() }
    }
    return $null
}

# Tai va cai ban moi vao thu muc dang chay. Tra ve thu muc da cap nhat.
function Install-TWUpdate($Info) {
    if (-not $Info.ZipUrl -or -not $Info.SumsUrl) { throw 'Bản phát hành thiếu LAWindows.zip hoặc SHA256SUMS.txt.' }
    $work = Join-Path $env:TEMP ('LAWindows-update-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    try {
        $sumsFile = Join-Path $work 'SHA256SUMS.txt'
        Invoke-TWDownload $Info.SumsUrl $sumsFile 'SHA256SUMS.txt'
        $sums = [IO.File]::ReadAllText($sumsFile)
        $zipFile = Join-Path $work 'LAWindows.zip'
        Invoke-TWDownload $Info.ZipUrl $zipFile "LAWindows $($Info.Latest)"
        $expect = Get-TWExpectedHash $sums 'LAWindows.zip'
        if (-not $expect -or $expect -ne (Get-TWFileSha256 $zipFile)) { throw 'File tải về không khớp mã SHA-256 – đã hủy cập nhật.' }

        Set-TWProgress 'Đang giải nén…'
        $stage = Join-Path $work 'stage'
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($zipFile, $stage)
        $src = $stage
        $inner = @(Get-ChildItem -LiteralPath $stage -Directory)
        if (-not (Test-Path (Join-Path $src 'LAWindows.ps1')) -and $inner.Count -eq 1) { $src = $inner[0].FullName }
        foreach ($need in 'LAWindows.ps1', 'lib\Common.ps1', 'version.txt') {
            if (-not (Test-Path -LiteralPath (Join-Path $src $need))) { throw "Gói cập nhật thiếu $need – đã hủy." }
        }

        $dst = (Resolve-Path $script:TWRoot).Path
        Set-TWProgress "Đang cập nhật $dst…"
        Copy-TWAppFiles -From $src -To $dst

        # Ban chay bang LAWindows.exe trong thu muc nay -> thay luon exe moi
        if ($Info.ExeUrl -and (Test-Path -LiteralPath (Join-Path $dst 'LAWindows.exe'))) {
            $exeFile = Join-Path $work 'LAWindows.exe'
            Invoke-TWDownload $Info.ExeUrl $exeFile 'LAWindows.exe'
            $e2 = Get-TWExpectedHash $sums 'LAWindows.exe'
            if ($e2 -and $e2 -eq (Get-TWFileSha256 $exeFile)) { try { Copy-Item -LiteralPath $exeFile -Destination (Join-Path $dst 'LAWindows.exe') -Force } catch { Write-TWLog "Không thay được LAWindows.exe: $($_.Exception.Message)" 'WARN' } }
        }
        # Ban sao cho lich tu dong trong Program Files cung phai moi
        $inst = Get-TWInstallDir
        if ($dst.TrimEnd('\') -ine $inst.TrimEnd('\') -and (Test-Path -LiteralPath (Join-Path $inst 'LAWindows-Cli.ps1'))) {
            try { Copy-TWAppFiles -From $src -To $inst } catch { Write-TWLog "Không cập nhật được bản trong $($inst): $($_.Exception.Message)" 'WARN' }
        }
        Write-TWLog "Đã cập nhật LAWindows $($Info.Current) → $($Info.Latest)" 'OK'
        return $dst
    } finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}

# Chep file chuong trinh: thay han lib/data, giu file nguoi dung (schedule-profile.json...). DLL dang mo thi bo qua (ten moi khac ten cu).
function Copy-TWAppFiles([string]$From, [string]$To) {
    if (-not (Test-Path -LiteralPath $To)) { New-Item -ItemType Directory -Path $To -Force | Out-Null }
    foreach ($sub in 'lib', 'data') {
        $s = Join-Path $From $sub; if (-not (Test-Path -LiteralPath $s)) { continue }
        $t = Join-Path $To $sub
        # Chep vao thu muc tam roi doi ten: neu loi giua chung thi ban cu van nguyen ven
        $new = "$t.new"; $old = "$t.old"
        foreach ($x in $new, $old) { if (Test-Path -LiteralPath $x) { Remove-Item -LiteralPath $x -Recurse -Force -ErrorAction Stop } }
        Copy-Item -LiteralPath $s -Destination $new -Recurse -Force -ErrorAction Stop
        if (Test-Path -LiteralPath $t) { Rename-Item -LiteralPath $t -NewName (Split-Path $old -Leaf) -ErrorAction Stop }
        try { Rename-Item -LiteralPath $new -NewName $sub -ErrorAction Stop }
        catch { if (Test-Path -LiteralPath $old) { Rename-Item -LiteralPath $old -NewName $sub -ErrorAction SilentlyContinue }; throw }
        Remove-Item -LiteralPath $old -Recurse -Force -ErrorAction SilentlyContinue
    }
    $binS = Join-Path $From 'bin'
    if (Test-Path -LiteralPath $binS) {
        $binT = Join-Path $To 'bin'; New-Item -ItemType Directory -Path $binT -Force | Out-Null
        foreach ($f in Get-ChildItem -LiteralPath $binS -File) { try { Copy-Item -LiteralPath $f.FullName -Destination $binT -Force -ErrorAction Stop } catch {} }
        foreach ($old in Get-ChildItem -LiteralPath $binT -File) { if (-not (Test-Path -LiteralPath (Join-Path $binS $old.Name))) { try { Remove-Item -LiteralPath $old.FullName -Force -ErrorAction Stop } catch {} } }
    }
    # File o thu muc goc: file chuong trinh (.ps1, .cmd) bat buoc; file phu (anh, tai lieu) dang bi khoa thi bo qua.
    # version.txt chep sau cung: neu loi giua chung thi lan sau van bao co ban moi de cap nhat lai.
    $files = @(Get-ChildItem -LiteralPath $From -File | Where-Object { $_.Name -ine 'LAWindows.exe' })
    foreach ($f in @($files | Where-Object { $_.Name -ine 'version.txt' }) + @($files | Where-Object { $_.Name -ieq 'version.txt' })) {
        try { Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $To $f.Name) -Force -ErrorAction Stop }
        catch {
            if ($f.Extension -in '.ps1', '.cmd', '.txt') { throw }
            Write-TWLog "Bỏ qua $($f.Name) (đang được dùng): $($_.Exception.Message)" 'WARN'
        }
    }
}
