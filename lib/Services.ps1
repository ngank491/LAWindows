# LAWindows - Dich vu Windows, che do nguon, tam dung Windows Update.
# Dich vu: luu kieu khoi dong ban dau vao services-backup.json truoc khi tat; nut Khoi phuc dua ve dung nhu cu.

function Get-TWServiceBackupPath { return (Join-Path $script:TWDataDir 'services-backup.json') }
function Read-TWServiceBackup {
    $p = Get-TWServiceBackupPath; $h = @{}
    if (Test-Path -LiteralPath $p) {
        try {
            $o = Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($pr in $o.PSObject.Properties) { $h[$pr.Name] = @{ Start = [int]$pr.Value.Start; Delayed = [int]$pr.Value.Delayed } }
        } catch { Write-TWLog "Không đọc được $p" 'WARN' }
    }
    return $h
}
function Save-TWServiceBackup([hashtable]$H) {
    $o = New-Object PSObject
    foreach ($k in $H.Keys) { $o | Add-Member -NotePropertyName $k -NotePropertyValue ([pscustomobject]$H[$k]) }
    ($o | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath (Get-TWServiceBackupPath) -Encoding UTF8
}

function ConvertTo-TWStartMode([int]$Start, [int]$Delayed) {
    switch ($Start) { 2 { if ($Delayed) { return 'delayed-auto' } else { return 'auto' } } 3 { return 'demand' } 4 { return 'disabled' } default { return 'demand' } }
}
function Get-TWStartModeText([string]$Mode) {
    switch ($Mode) { 'auto' { 'Tự động' } 'delayed-auto' { 'Tự động (trễ)' } 'demand' { 'Thủ công' } 'disabled' { 'Đã tắt' } default { $Mode } }
}

# May co may in that khong (khong tinh may in ao: PDF, XPS, OneNote, Fax)?
function Test-TWHasRealPrinter {
    try {
        $p = @(Get-CimInstance Win32_Printer -ErrorAction Stop | Where-Object { $_.Name -notmatch 'PDF|XPS|OneNote|Fax|Send To' -and $_.PortName -notmatch '^(PORTPROMPT|nul|SHRFAX|FILE)' })
        return ($p.Count -gt 0)
    } catch { return $true }
}

function Get-TWServiceList {
    param([object]$SystemIsHdd = $null)
    $defs = Import-TWJson 'data\services.json'
    $bk = Read-TWServiceBackup
    $printer = $null
    foreach ($d in $defs) {
        $st = Get-TWServiceStart $d.name
        if (-not $st) { continue }   # dich vu khong co tren may nay
        $svc = Get-Service -Name $d.name -ErrorAction SilentlyContinue
        $mode = ConvertTo-TWStartMode $st.Start $st.Delayed
        $rec = [bool]$d.recommended
        $note = ''
        if ($d.when -eq 'hdd') {
            $rec = ($SystemIsHdd -eq $true)
            if ($SystemIsHdd -eq $false) { $note = 'Máy dùng SSD – nên để nguyên' } elseif ($SystemIsHdd -eq $true) { $note = 'Máy dùng HDD – nên tắt' }
        }
        if ($d.when -eq 'noprinter') {
            if ($null -eq $printer) { $printer = Test-TWHasRealPrinter }
            if ($printer) { $note = 'Máy có máy in – không nên tắt' } else { $note = 'Không thấy máy in nào – tắt được nếu không cần in, kể cả in ra PDF' }
        }
        [pscustomobject]@{
            Name = $d.name; Title = $d.title; Group = $d.group; Desc = $d.desc; Recommended = $rec; Note = $note
            Mode = $mode; ModeText = (Get-TWStartModeText $mode); Running = [bool]($svc -and $svc.Status -eq 'Running')
            HasBackup = $bk.ContainsKey($d.name)
        }
    }
}

function Disable-TWService($Item) {
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator.' }
    if ($Item.Mode -eq 'disabled') { return $false }
    $bk = Read-TWServiceBackup
    if (-not $bk.ContainsKey($Item.Name)) { $st = Get-TWServiceStart $Item.Name; $bk[$Item.Name] = @{ Start = $st.Start; Delayed = $st.Delayed }; Save-TWServiceBackup $bk }
    Set-TWServiceStart $Item.Name 'disabled'
    Write-TWLog "Đã tắt dịch vụ $($Item.Title) ($($Item.Name)), trước đó: $($Item.ModeText)" 'OK'
    return $true
}

function Restore-TWService($Item) {
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator.' }
    $bk = Read-TWServiceBackup
    if (-not $bk.ContainsKey($Item.Name)) { return $false }
    $b = $bk[$Item.Name]
    $mode = ConvertTo-TWStartMode $b.Start $b.Delayed
    Set-TWServiceStart $Item.Name $mode
    if ($mode -in 'auto', 'delayed-auto') { Start-Service -Name $Item.Name -ErrorAction SilentlyContinue }
    [void]$bk.Remove($Item.Name); Save-TWServiceBackup $bk
    Write-TWLog "Đã khôi phục dịch vụ $($Item.Title) ($($Item.Name)) về $(Get-TWStartModeText $mode)" 'OK'
    return $true
}

# ---------- Che do nguon ----------
$script:TWUltimateScheme = 'e9a42b02-d5df-448d-aa00-03f14749eb61'
function ConvertFrom-TWPowerCfgList([string[]]$Lines) {
    foreach ($l in $Lines) {
        if ($l -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})\s+\((.+)\)\s*(\*)?\s*$') {
            [pscustomobject]@{ Guid = $Matches[1].ToLowerInvariant(); Name = $Matches[2].Trim(); Active = [bool]$Matches[3] }
        }
    }
}
function Get-TWPowerPlans { return @(ConvertFrom-TWPowerCfgList @(& powercfg.exe /list)) }
function Set-TWPowerPlan([string]$Guid) {
    $o = & powercfg.exe /setactive $Guid 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Không đổi được chế độ nguồn: $o" }
    Write-TWLog "Đã chuyển chế độ nguồn ($Guid)" 'OK'
}
# Them che do "Hieu suat toi da" (Ultimate Performance). Tra ve GUID moi.
function Add-TWUltimatePlan {
    # Da co (ban goc hoac ban sao cung ten) thi dung lai, khong nhan ban them
    # (GUID da tao duoc ghi lai: ten che do bi doi theo ngon ngu / bang ma nen khong du tin cay)
    $state = Read-TWState
    $have = @(Get-TWPowerPlans | Where-Object { $_.Guid -eq $script:TWUltimateScheme -or $_.Guid -eq [string]$state['power|ultimate'] -or $_.Name -match 'Ultimate Performance|Hiệu suất tối đa|Hiệu suất cao nhất' })
    if ($have) { return $have[0].Guid }
    $o = (& powercfg.exe -duplicatescheme $script:TWUltimateScheme 2>&1) -join ' '
    if ($o -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') {
        $g = $Matches[1].ToLowerInvariant(); $state['power|ultimate'] = $g; Save-TWState $state
        Write-TWLog 'Đã thêm chế độ nguồn Hiệu suất tối đa' 'OK'; return $g
    }
    throw "Máy này không hỗ trợ chế độ Hiệu suất tối đa: $o"
}
function Test-TWHasBattery { try { return [bool](Get-CimInstance Win32_Battery -ErrorAction Stop) } catch { return $false } }

# ---------- Tam dung Windows Update ----------
$script:TWWuUx = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
$script:TWWuPauseNames = 'PauseFeatureUpdatesStartTime', 'PauseFeatureUpdatesEndTime', 'PauseQualityUpdatesStartTime', 'PauseQualityUpdatesEndTime', 'PauseUpdatesStartTime', 'PauseUpdatesExpiryTime'

function ConvertFrom-TWUtcText([string]$Text) {
    $d = [datetime]::MinValue
    $styles = [Globalization.DateTimeStyles]::AdjustToUniversal -bor [Globalization.DateTimeStyles]::AssumeUniversal
    if ([datetime]::TryParse($Text, [Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$d)) { return [datetime]::SpecifyKind($d, 'Utc').ToLocalTime() }
    return $null
}

# Ngay het tam dung (gio dia phuong) hoac $null neu khong tam dung.
function Get-TWUpdatePause {
    $v = $null
    try { $v = (Get-ItemProperty -LiteralPath $script:TWWuUx -Name PauseUpdatesExpiryTime -ErrorAction Stop).PauseUpdatesExpiryTime } catch { return $null }
    $local = ConvertFrom-TWUtcText ([string]$v)
    if (-not $local -or $local -le (Get-Date)) { return $null }
    return $local
}

function Set-TWUpdatePause([int]$Weeks) {
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator.' }
    if ($Weeks -lt 1 -or $Weeks -gt 5) { throw 'Chỉ tạm dừng được 1–5 tuần.' }
    $now = (Get-Date).ToUniversalTime(); $end = $now.AddDays(7 * $Weeks)
    $f = 'yyyy-MM-ddTHH:mm:ssZ'; $ic = [Globalization.CultureInfo]::InvariantCulture
    $s = $now.ToString($f, $ic); $e = $end.ToString($f, $ic)
    if (-not (Test-Path -LiteralPath $script:TWWuUx)) { New-Item -Path $script:TWWuUx -Force | Out-Null }
    $vals = [ordered]@{ PauseFeatureUpdatesStartTime = $s; PauseFeatureUpdatesEndTime = $e; PauseQualityUpdatesStartTime = $s; PauseQualityUpdatesEndTime = $e; PauseUpdatesStartTime = $s; PauseUpdatesExpiryTime = $e }
    foreach ($k in $vals.Keys) { Set-ItemProperty -LiteralPath $script:TWWuUx -Name $k -Value $vals[$k] -Type String }
    $until = $end.ToLocalTime()
    Write-TWLog "Đã tạm dừng Windows Update $Weeks tuần (đến $($until.ToString('dd/MM/yyyy')))" 'OK'
    return $until
}

function Resume-TWUpdates {
    if (-not (Test-TWAdmin)) { throw 'Cần quyền Administrator.' }
    foreach ($k in $script:TWWuPauseNames) { Remove-ItemProperty -LiteralPath $script:TWWuUx -Name $k -ErrorAction SilentlyContinue }
    Write-TWLog 'Đã cho Windows Update chạy lại' 'OK'
}
