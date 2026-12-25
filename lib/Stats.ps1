# LAWindows - Thong ke an danh so may dang dung (tat duoc trong trang Gioi thieu).
# Moi ngay gui toi da mot lan: ma may ngau nhien (tao lan dau, khong lay tu phan cung), phien ban LAWindows,
# ban Windows, RAM, so luong CPU, ngon ngu. Khong gui ten may, ten nguoi dung, IP noi bo hay du lieu ca nhan.
# Dia chi nhan nam o data\update.json (statsUrl); de trong thi khong gui gi.

function Get-TWStatsUrl {
    $u = [string](Get-TWUpdateConfig).statsUrl
    if ($u -match '^https://[^\s"]+$') { return $u }
    return ''
}
function Test-TWStatsEnabled {
    $st = Get-TWSettings
    return (-not ($st.PSObject.Properties.Name -contains 'stats') -or [bool]$st.stats)
}
# May moi (chua tung gui, chua chon bat/tat): phai hoi truoc roi moi gui
function Test-TWStatsNeedConsent {
    if (-not (Get-TWStatsUrl)) { return $false }
    $names = @((Get-TWSettings).PSObject.Properties.Name)
    return ($names -notcontains 'stats' -and $names -notcontains 'lastStatsPing')
}
function Set-TWStatsEnabled([bool]$On) {
    $st = Get-TWSettings
    $st | Add-Member -NotePropertyName stats -NotePropertyValue $On -Force
    Save-TWSettings $st
}
function Get-TWInstallId {
    $st = Get-TWSettings
    if ([string]$st.installId -notmatch '^[0-9a-f]{32}$') {
        $st | Add-Member -NotePropertyName installId -NotePropertyValue ([guid]::NewGuid().ToString('N')) -Force
        Save-TWSettings $st
    }
    return [string]$st.installId
}
function Get-TWStatsPayload {
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
    $ram = 0; try { $ram = [Math]::Round((Get-TWMemoryStatus).Total / 1GB) } catch {}
    $o = [ordered]@{
        id    = Get-TWInstallId
        v     = Get-TWVersion
        build = [string][Environment]::OSVersion.Version.Build
        ver   = [string]$(if ($cv.DisplayVersion) { $cv.DisplayVersion } else { $cv.ReleaseId })
        ed    = [string]$cv.EditionID
        arch  = $(if ([Environment]::Is64BitOperatingSystem) { '64-bit' } else { '32-bit' })
        ram   = [int]$ram
        cpu   = [Environment]::ProcessorCount
        lang  = [Globalization.CultureInfo]::CurrentUICulture.Name
    }
    return ($o | ConvertTo-Json -Compress)
}
# Bat dau gui o nen (khong cho). Tra ve job hoac $null neu khong can gui.
function Start-TWStatsPing([switch]$Force) {
    $url = Get-TWStatsUrl
    if (-not $url -or -not (Test-TWStatsEnabled) -or (-not $Force -and (Test-TWStatsNeedConsent))) { return $null }
    $today = (Get-Date).ToString('yyyy-MM-dd')
    if (-not $Force -and [string](Get-TWSettings).lastStatsPing -eq $today) { return $null }
    $job = New-Object LAWindows.HttpJob
    $job.Url = $url; $job.Body = Get-TWStatsPayload; $job.Accept = '*/*'; $job.TimeoutMs = 20000
    return $job.Start()
}
# Goi khi job xong: ghi nhan da gui hom nay
function Complete-TWStatsPing($Job) {
    if (-not $Job -or $Job.Error) { return $false }
    $st = Get-TWSettings
    $st | Add-Member -NotePropertyName lastStatsPing -NotePropertyValue ((Get-Date).ToString('yyyy-MM-dd')) -Force
    Save-TWSettings $st
    return $true
}
