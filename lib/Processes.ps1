# LAWindows - Tien trinh nang: xem chuong trinh dang dung nhieu RAM/CPU, dong chuong trinh, giai phong RAM.

# Tien trinh he thong: khong cho dong (dong se treo hoac khoi dong lai may).
$script:TWCriticalProcesses = @('System', 'Registry', 'smss', 'csrss', 'wininit', 'winlogon', 'services', 'lsass', 'LsaIso', 'svchost',
    'fontdrvhost', 'dwm', 'Memory Compression', 'MsMpEng', 'NisSrv', 'SecurityHealthService', 'SgrmBroker', 'audiodg', 'spoolsv',
    'WUDFHost', 'conhost', 'sihost', 'ctfmon', 'taskhostw', 'RuntimeBroker', 'explorer', 'StartMenuExperienceHost', 'ShellExperienceHost',
    'TextInputHost', 'SearchHost', 'SearchIndexer', 'dllhost', 'smartscreen', 'Secure System', 'vmmem', 'WmiPrvSE', 'LAWindows')

function Get-TWMemoryStatus {
    $m = [LAWindows.Procs]::Memory()
    return [pscustomobject]@{ Total = [long]$m[0]; Available = [long]$m[1]; Load = [int]$m[2]; Used = [long]($m[0] - $m[1]) }
}

function Test-TWProcessProtected([string]$Name, [int]$SessionId, [int[]]$Ids) {
    if ($SessionId -eq 0) { return $true }                      # dich vu he thong
    if ($script:TWCriticalProcesses -contains $Name) { return $true }
    if ($Ids -contains $PID) { return $true }                   # chinh LAWindows
    return $false
}

# Gom tien trinh theo ten (vd Chrome co nhieu tien trinh con) va sap xep theo RAM.
function ConvertTo-TWProcessGroups($Snapshot, [int]$CurrentSession = -1) {
    if ($CurrentSession -lt 0) { $CurrentSession = [Diagnostics.Process]::GetCurrentProcess().SessionId }
    $groups = @{}
    foreach ($p in $Snapshot) {
        # Bo qua chuong trinh cua nguoi dung khac (chuyen nguoi dung nhanh, Remote Desktop)
        if ($p.SessionId -ne 0 -and $p.SessionId -ne $CurrentSession) { continue }
        $k = $p.Name.ToLowerInvariant()
        if (-not $groups.ContainsKey($k)) {
            $groups[$k] = [pscustomobject]@{ Name = $p.Name; Description = $p.Description; Path = $p.Path; Count = 0; Memory = [long]0; Cpu = 0.0
                Hung = $false; Ids = (New-Object System.Collections.Generic.List[int]); SessionId = $p.SessionId; Protected = $false }
        }
        $g = $groups[$k]
        $g.Count++; $g.Memory += $p.WorkingSet; $g.Cpu += $p.Cpu; $g.Ids.Add($p.Id)
        if ($p.Hung) { $g.Hung = $true }
        if (-not $g.Description -and $p.Description) { $g.Description = $p.Description }
        if (-not $g.Path -and $p.Path) { $g.Path = $p.Path }
        if ($p.SessionId -eq 0) { $g.SessionId = 0 }
    }
    $out = foreach ($g in $groups.Values) {
        $g.Protected = Test-TWProcessProtected $g.Name $g.SessionId @($g.Ids)
        if (-not $g.Description) { $g.Description = $g.Name }
        $g
    }
    return @($out | Sort-Object Memory -Descending)
}

function Get-TWProcessGroups([int]$SampleMs = 800) {
    return ConvertTo-TWProcessGroups ([LAWindows.Procs]::Snapshot($SampleMs))
}

# Dong mot nhom tien trinh. Tra ve so tien trinh da dong / loi.
function Stop-TWProcessGroup($Group) {
    if ($Group.Protected) { throw "$($Group.Name) là tiến trình hệ thống, không thể đóng." }
    $ok = 0; $fail = 0
    $session = [Diagnostics.Process]::GetCurrentProcess().SessionId
    foreach ($id in $Group.Ids) {
        # Danh sach co the da cu: kiem tra lai ten va phien truoc khi dong, phong khi Windows da
        # cap lai so hieu tien trinh nay cho mot chuong trinh khac.
        $p = Get-Process -Id $id -ErrorAction SilentlyContinue
        if (-not $p) { continue }
        if ($p.ProcessName -ne $Group.Name -or $p.SessionId -ne $session -or $id -eq $PID) {
            Write-TWLog "Bỏ qua tiến trình ${id}: không còn là $($Group.Name) của phiên này" 'WARN'; continue
        }
        try { $p.Kill(); $ok++ } catch { if (Get-Process -Id $id -ErrorAction SilentlyContinue) { $fail++ } }
    }
    Write-TWLog "Đã đóng $($Group.Description) ($($Group.Name)): $ok tiến trình$(if ($fail) { ", $fail không đóng được" })" $(if ($fail) { 'WARN' } else { 'OK' })
    return [pscustomobject]@{ Stopped = $ok; Failed = $fail }
}

# Thu gon bo nho cua chuong trinh chay nen. Windows nap lai khi chuong trinh can, nen hieu qua chi tam thoi.
function Invoke-TWTrimMemory {
    $before = Get-TWMemoryStatus
    $n = [LAWindows.Procs]::TrimWorkingSets(@($PID))
    Start-Sleep -Milliseconds 400
    $after = Get-TWMemoryStatus
    $freed = [Math]::Max([long]0, [long]($after.Available - $before.Available))
    Write-TWLog "Giải phóng RAM: thu gọn $n chương trình chạy nền, RAM trống tăng $(Format-TWSize $freed)" 'OK'
    return [pscustomobject]@{ Trimmed = $n; Freed = [long]$freed; Before = $before; After = $after }
}
