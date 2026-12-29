# LAWindows - Go ung dung (kieu Bulk Crap Uninstaller) + quet phan sot co cham diem do tin cay

$script:TWCancel = $false
$script:TWBloat = $null

$script:TWUninstallSources = @(
    @{ Path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'; Scope = 'Máy'; Arch = 'x64' },
    @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'; Scope = 'Máy'; Arch = 'x86' },
    @{ Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall'; Scope = 'Người dùng'; Arch = '' }
)

# Ten thu muc / khoa registry qua chung chung, khong bao gio coi la phan sot chi vi trung ten.
$script:TWGenericNames = @('update', 'updater', 'updates', 'common', 'commonfiles', 'data', 'temp', 'tmp', 'cache', 'config', 'tools', 'tool', 'app', 'apps',
    'setup', 'install', 'installer', 'plugins', 'plugin', 'microsoft', 'windows', 'google', 'intel', 'nvidia', 'amd', 'realtek', 'packages', 'programs',
    'classes', 'policies', 'wow6432node', 'clients', 'registeredapplications', 'odbc', 'software', 'system', 'user', 'users', 'default', 'shared', 'runtime',
    'driver', 'drivers', 'service', 'services', 'logs', 'log', 'settings', 'local', 'roaming', 'documents', 'downloads', 'desktop', 'microsoftcorporation',
    'oracle', 'java', 'python', 'node', 'nodejs', 'git', 'adobe', 'mozilla', 'apple', 'dell', 'hp', 'lenovo', 'asus', 'acer')

# ---------- Chuan hoa ten ----------
function Get-TWCleanName([string]$Name) {
    if (-not $Name) { return '' }
    $n = $Name -replace '\(.*?\)', ' ' -replace '\[.*?\]', ' '
    $n = $n -replace '(?i)\b(x64|x86|64-bit|32-bit|64 bit|32 bit|amd64|arm64|win64|win32)\b', ' '
    $n = $n -replace '(?i)\bv?\d+(\.\d+)+[a-z]?\b', ' '
    $n = $n -replace '(?i)\b(version|ver\.|setup|installer|uninstall)\b', ' '
    $n = ($n -replace '\s{2,}', ' ').Trim(' ', '-', '_', '.', ',')
    if (-not $n) { $n = $Name }
    return $n
}

function Get-TWCleanPublisher([string]$Publisher) {
    if (-not $Publisher) { return '' }
    $p = $Publisher
    for ($i = 0; $i -lt 3; $i++) {
        $p = $p -replace '(?i)[,\s]+(inc\.?|llc|l\.l\.c\.|ltd\.?|limited|co\.?,?\s*ltd\.?|corporation|corp\.?|gmbh|s\.a\.|b\.v\.|ag|software|technologies|technology|company|co\.)\s*$', ''
    }
    return $p.Trim(' ', ',', '.')
}

function Get-TWKey([string]$s) { if (-not $s) { return '' }; return ($s.ToLowerInvariant() -replace '[^\p{L}\p{Nd}]', '') }

function Test-TWDistinctive([string]$Key) { return ($Key.Length -ge 4 -and $script:TWGenericNames -notcontains $Key) }

# ---------- Doc danh sach ung dung ----------
function Get-TWBloatConfig {
    if (-not $script:TWBloat) { $script:TWBloat = Import-TWJson 'data\bloatware.json' }
    return $script:TWBloat
}

function Test-TWWildcardList([string]$Name, $Patterns) {
    foreach ($p in @($Patterns)) { if ($Name -like $p) { return $true } }
    return $false
}

function Split-TWCommandLine([string]$Cmd) {
    if (-not $Cmd) { return @('', '') }
    $c = $Cmd.Trim()
    if ($c.StartsWith('"')) {
        $end = $c.IndexOf('"', 1)
        if ($end -gt 0) { return @($c.Substring(1, $end - 1), $c.Substring($end + 1).Trim()) }
    }
    $m = [regex]::Match($c, '^(.+?\.(exe|cmd|bat|com))(\s+.*)?$', 'IgnoreCase')
    if ($m.Success) { return @($m.Groups[1].Value, $m.Groups[3].Value.Trim()) }
    return @($c, '')
}

function Get-TWInstallerType($App) {
    $u = [string]$App.UninstallString
    if ($App.IsMsi) { return 'MSI' }
    if ($App.InnoPath -or $u -match '(?i)unins\d{3}\.exe') { return 'Inno Setup' }
    if ($u -match '(?i)\bUpdate\.exe"?\s+--uninstall') { return 'Squirrel' }
    return 'EXE'
}

function Get-TWInstalledApps {
    param([switch]$IncludeSystem, [switch]$IncludeStore)
    $list = New-Object System.Collections.Generic.List[object]
    foreach ($src in $script:TWUninstallSources) {
        $keys = @(Get-ChildItem -Path $src.Path -ErrorAction SilentlyContinue)
        foreach ($k in $keys) {
            try {
                if ($k.PSChildName -eq 'LAWindows') { continue }   # chinh LAWindows: go o trang Gioi thieu
                $name = [string]$k.GetValue('DisplayName')
                if ([string]::IsNullOrWhiteSpace($name)) { continue }
                if ($k.GetValue('ParentKeyName') -or ([string]$k.GetValue('ReleaseType')) -match '(?i)update|hotfix') { continue }
                $isSystem = ([int]$k.GetValue('SystemComponent', 0) -eq 1)
                if ($isSystem -and -not $IncludeSystem) { continue }
                $uninst = [string]$k.GetValue('UninstallString')
                $quiet = [string]$k.GetValue('QuietUninstallString')
                $keyName = $k.PSChildName
                $isMsi = ([int]$k.GetValue('WindowsInstaller', 0) -eq 1) -or ($uninst -match '(?i)msiexec')
                $productCode = $null
                if ($isMsi) {
                    if ($keyName -match '^\{[0-9A-Fa-f\-]{36}\}$') { $productCode = $keyName }
                    elseif ($uninst -match '(\{[0-9A-Fa-f\-]{36}\})') { $productCode = $Matches[1] }
                }
                $loc = [string]$k.GetValue('InstallLocation')
                $inno = [string]$k.GetValue('Inno Setup: App Path')
                if (-not $loc -and $inno) { $loc = $inno }
                $sizeKb = 0; try { $sizeKb = [long]$k.GetValue('EstimatedSize', 0) } catch {}
                $date = $null
                $ds = [string]$k.GetValue('InstallDate')
                if ($ds -match '^\d{8}$') { try { $date = [datetime]::ParseExact($ds, 'yyyyMMdd', $null) } catch {} }
                $app = [pscustomobject]@{
                    Kind = 'Win32'; Name = $name.Trim(); Publisher = ([string]$k.GetValue('Publisher')).Trim(); Version = [string]$k.GetValue('DisplayVersion')
                    InstallDate = $date; SizeBytes = $sizeKb * 1KB; InstallLocation = $loc.Trim().Trim('"').TrimEnd('\'); UninstallString = $uninst
                    QuietUninstallString = $quiet; IsMsi = $isMsi; ProductCode = $productCode; InnoPath = $inno; RegistryPath = $k.Name
                    Scope = $src.Scope; Arch = $src.Arch; IsSystem = $isSystem; NoRemove = ([int]$k.GetValue('NoRemove', 0) -eq 1)
                    DisplayIcon = [string]$k.GetValue('DisplayIcon'); InstallerType = ''; Orphaned = $false; Bloat = $false; Protected = $false
                    PackageFullName = $null; FriendlyNote = ''
                }
                $app.InstallerType = Get-TWInstallerType $app
                if (-not $isMsi) {
                    $exe = Expand-TWPath (Split-TWCommandLine $uninst)[0]
                    if (-not $uninst) { $app.Orphaned = $true; $app.FriendlyNote = 'Không có trình gỡ' }
                    elseif (Test-TWLocalPathMissing $exe) { $app.Orphaned = $true; $app.FriendlyNote = 'Thiếu trình gỡ (mục hỏng)' }
                }
                $list.Add($app)
            } catch { }
        }
    }

    if ($IncludeStore) {
        $cfg = Get-TWBloatConfig
        $pkgs = @(Get-AppxPackage -PackageTypeFilter Main -ErrorAction SilentlyContinue | Where-Object { -not $_.IsFramework -and $_.SignatureKind -ne 'System' -and -not $_.NonRemovable })
        foreach ($p in $pkgs) {
            $pub = if ($p.Publisher -match 'CN=([^,]+)') { $Matches[1] } else { $p.Publisher }
            $display = $p.Name; $bloat = $false; $note = ''
            foreach ($b in $cfg.apps) {
                if ($p.Name -like $b.pattern) { $display = "$($b.name)  [$($p.Name)]"; $bloat = [bool]$b.recommended; if ($bloat) { $note = 'Gợi ý gỡ' }; break }
            }
            $prot = Test-TWWildcardList $p.Name $cfg.protected
            if ($prot) { $note = 'Được bảo vệ' }
            $list.Add([pscustomobject]@{
                Kind = 'Store'; Name = $display; Publisher = $pub; Version = [string]$p.Version; InstallDate = $null; SizeBytes = 0
                InstallLocation = $p.InstallLocation; UninstallString = ''; QuietUninstallString = ''; IsMsi = $false; ProductCode = $null; InnoPath = ''
                RegistryPath = ''; Scope = 'Người dùng'; Arch = [string]$p.Architecture; IsSystem = $false; NoRemove = $prot; DisplayIcon = ''
                InstallerType = 'Store (Appx)'; Orphaned = $false; Bloat = $bloat; Protected = $prot; PackageFullName = $p.PackageFullName
                PackageName = $p.Name; FriendlyNote = $note
            })
        }
    }
    return , $list
}

# ---------- Chay trinh go ----------
function Test-TWNsisInstaller([string]$Exe) {
    try {
        $fs = [IO.File]::OpenRead($Exe)
        try {
            $len = [int][Math]::Min($fs.Length, 4MB)
            $buf = New-Object byte[] $len
            [void]$fs.Read($buf, 0, $len)
            $text = [Text.Encoding]::ASCII.GetString($buf)
            return ($text.Contains('Nullsoft') -or $text.Contains('NullsoftInst'))
        } finally { $fs.Dispose() }
    } catch { return $false }
}

function Get-TWUninstallCommand {
    param($App, [bool]$Quiet)
    if ($App.IsMsi -and $App.ProductCode) {
        $argStr = "/x $($App.ProductCode) /norestart"
        if ($Quiet) { $argStr += ' /qn' }
        return @{ Exe = "$env:WINDIR\System32\msiexec.exe"; Args = $argStr; Quiet = $Quiet }
    }
    if ($Quiet -and $App.QuietUninstallString) {
        $parts = Split-TWCommandLine $App.QuietUninstallString
        return @{ Exe = (Expand-TWPath $parts[0]); Args = $parts[1]; Quiet = $true }
    }
    $parts = Split-TWCommandLine $App.UninstallString
    $exe = Expand-TWPath $parts[0]; $argStr = $parts[1]
    $isQuiet = $false
    if ($Quiet) {
        switch ($App.InstallerType) {
            'Inno Setup' { $argStr = ($argStr + ' /VERYSILENT /SUPPRESSMSGBOXES /NORESTART').Trim(); $isQuiet = $true }
            'Squirrel' { if ($argStr -notmatch '(?i)\s-s\b') { $argStr = ($argStr + ' -s').Trim() }; $isQuiet = $true }
            default {
                if ($exe -and (Test-Path -LiteralPath $exe) -and (Test-TWNsisInstaller $exe)) {
                    if ($argStr -notmatch '(?i)(^|\s)/S(\s|$)') { $argStr = ($argStr + ' /S').Trim() }
                    $isQuiet = $true
                }
            }
        }
    }
    return @{ Exe = $exe; Args = $argStr; Quiet = $isQuiet }
}

# Cho tien trinh go va cac tien trinh con (nhieu trinh go tu sao chep sang %TEMP% roi chay lai).
function Wait-TWProcessTree {
    param([System.Diagnostics.Process]$Process, [int]$TimeoutMinutes = 60, [string]$RegistryPath = '')
    $tracked = New-Object 'System.Collections.Generic.HashSet[int]'
    [void]$tracked.Add($Process.Id)
    $deadline = (Get-Date).AddMinutes($TimeoutMinutes); $goneAt = $null
    while ((Get-Date) -lt $deadline) {
        if ($script:TWCancel) { Write-TWLog 'Người dùng ngừng chờ trình gỡ' 'WARN'; return $false }
        $all = @(Get-CimInstance Win32_Process -Property ProcessId, ParentProcessId, Name -ErrorAction SilentlyContinue)
        $changed = $true
        while ($changed) {
            $changed = $false
            foreach ($p in $all) { if ($tracked.Contains([int]$p.ParentProcessId) -and $tracked.Add([int]$p.ProcessId)) { $changed = $true } }
        }
        $alive = @($all | Where-Object { $tracked.Contains([int]$_.ProcessId) -or $_.Name -match '^(Au_\.exe|Un_A\.exe|Un\.exe|_iu\w*\.tmp|_un\w*\.tmp)$' })
        if ($alive.Count -eq 0) { return $true }
        # Trinh go xong nhung de lai trang web gop y / Explorer / tien trinh phu: khong cho nhung thu do
        if ($RegistryPath -and $Process.HasExited -and -not (Test-Path -LiteralPath ('Registry::' + $RegistryPath))) {
            if (-not $goneAt) { $goneAt = Get-Date }
            $real = @($alive | Where-Object { $_.Name -notmatch '^(explorer|chrome|msedge|firefox|browser|brave|opera|iexplore|msedgewebview2|conhost)\.exe$' })
            $waited = ((Get-Date) - $goneAt).TotalSeconds
            if (($real.Count -eq 0 -and $waited -ge 3) -or $waited -ge 30) { return $true }
        }
        for ($i = 0; $i -lt 5; $i++) { Start-Sleep -Milliseconds 100; Invoke-TWPump }
    }
    Write-TWLog 'Hết thời gian chờ trình gỡ' 'WARN'
    return $false
}

function Uninstall-TWApp {
    param($App, [bool]$Quiet = $true, [switch]$AllUsers)
    $script:TWCancel = $false
    if ($App.Protected) { return [pscustomobject]@{ Success = $false; Message = 'Ứng dụng hệ thống được bảo vệ, không gỡ' } }

    if ($App.Kind -eq 'Store') {
        try {
            Write-TWLog "Gỡ ứng dụng Store: $($App.PackageFullName)"
            # Chay o runspace rieng: moi ung dung mat vai giay, cua so khong bi do
            $res = @(Invoke-TWBackground -Arguments @([string]$App.PackageName, [string]$App.PackageFullName, [bool]$AllUsers) -Script {
                $ProgressPreference = 'SilentlyContinue'
                try {
                    if ($args[2]) {
                        $name = $args[0]
                        Get-AppxPackage -AllUsers -Name $name -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction Stop
                        Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq $name } |
                            ForEach-Object { Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null }
                    } else { Remove-AppxPackage -Package $args[1] -ErrorAction Stop }
                    'ok'
                } catch { $_.Exception.Message }
            })
            if ($res -notcontains 'ok') { throw $(if ($res) { [string]$res[-1] } else { 'Đã dừng' }) }
            Write-TWLog "Đã gỡ $($App.Name)" 'OK'
            return [pscustomobject]@{ Success = $true; Message = 'Đã gỡ' }
        } catch {
            Write-TWLog "Gỡ $($App.Name) lỗi: $($_.Exception.Message)" 'ERROR'
            return [pscustomobject]@{ Success = $false; Message = $_.Exception.Message }
        }
    }

    if ($App.Orphaned) { return [pscustomobject]@{ Success = $false; Message = 'Thiếu trình gỡ – dùng "Xóa mục hỏng" rồi quét phần sót' } }
    $cmd = Get-TWUninstallCommand -App $App -Quiet $Quiet
    if (-not $cmd.Exe) { return [pscustomobject]@{ Success = $false; Message = 'Không đọc được lệnh gỡ' } }
    Write-TWLog ("Gỡ {0}: `"{1}`" {2}" -f $App.Name, $cmd.Exe, $cmd.Args)
    try {
        $psi = @{ FilePath = $cmd.Exe; PassThru = $true; ErrorAction = 'Stop' }
        if ($cmd.Args) { $psi.ArgumentList = $cmd.Args }
        $wd = Split-Path -Parent $cmd.Exe
        if ($wd -and (Test-Path -LiteralPath $wd)) { $psi.WorkingDirectory = $wd }
        $proc = Start-Process @psi
        $null = $proc.Handle   # PowerShell 5.1: giu handle de doc duoc ExitCode
        $finished = Wait-TWProcessTree -Process $proc -RegistryPath $App.RegistryPath
        $code = $null; try { $code = $proc.ExitCode } catch {}
        $stillThere = $false
        if ($App.RegistryPath) { $stillThere = Test-Path -LiteralPath ('Registry::' + $App.RegistryPath) }
        $ok = $finished -and -not $stillThere
        $msg = if ($ok) { 'Đã gỡ' } elseif (-not $finished) { 'Đã ngừng chờ' } elseif ($code -in 1602, 1223) { 'Đã hủy' } else { "Trình gỡ kết thúc (mã $code) nhưng ứng dụng vẫn còn trong danh sách" }
        Write-TWLog ("{0}: {1}" -f $App.Name, $msg) ($(if ($ok) { 'OK' } else { 'WARN' }))
        return [pscustomobject]@{ Success = $ok; Message = $msg; ExitCode = $code; Quiet = $cmd.Quiet }
    } catch {
        Write-TWLog "Không chạy được trình gỡ của $($App.Name): $($_.Exception.Message)" 'ERROR'
        return [pscustomobject]@{ Success = $false; Message = $_.Exception.Message }
    }
}

function Remove-TWOrphanEntry($App) {
    if (-not $App.RegistryPath) { return $false }
    $ps = 'Registry::' + $App.RegistryPath
    if (-not (Test-Path -LiteralPath $ps)) { return $true }
    $bak = Backup-TWRegistryKey -Path $App.RegistryPath -Label ('uninstall_' + $App.Name)
    if (-not $bak) { return $false }
    try { Remove-Item -LiteralPath $ps -Recurse -Force -ErrorAction Stop; Write-TWLog "Đã xóa mục hỏng: $($App.Name)" 'OK'; return $true }
    catch { Write-TWLog "Không xóa được mục $($App.RegistryPath): $($_.Exception.Message)" 'ERROR'; return $false }
}

# ---------- Quet phan sot ----------
function Get-TWAppInstallDir($App) {
    $cands = @()
    if ($App.InstallLocation) { $cands += $App.InstallLocation }
    if ($App.InnoPath) { $cands += $App.InnoPath }
    foreach ($s in @($App.UninstallString, $App.DisplayIcon)) {
        if (-not $s -or $s -match '(?i)msiexec|--uninstall-app-id') { continue }   # ung dung web (PWA) dung chung thu muc cua trinh duyet
        $exe = Expand-TWPath ((Split-TWCommandLine ($s -replace ',\s*-?\d+$', ''))[0])
        if ($exe -and $exe -match '^[a-zA-Z]:\\') { $cands += (Split-Path -Parent $exe) }
    }
    foreach ($c in $cands) {
        $c = $c.Trim().Trim('"').TrimEnd('\')
        if (-not $c -or $c -notmatch '^[a-zA-Z]:\\') { continue }
        # bo qua thu muc chung (vd uninstaller nam trong Windows hoac Program Files goc)
        if (Test-TWProtectedPath $c) { continue }
        if ((Split-Path -Leaf $c) -match '(?i)^(uninstall|uninst|_uninst|bin)$') { $c = Split-Path -Parent $c; if (Test-TWProtectedPath $c) { continue } }
        return $c
    }
    return $null
}

function New-TWLeftoverBag { return @{} }

function Add-TWEvidence {
    param([hashtable]$Bag, [string]$Type, [string]$Path, [int]$Score, [string]$Reason, $Extra = $null)
    $key = "$Type|$($Path.ToLowerInvariant())"
    if (-not $Bag.ContainsKey($key)) {
        $Bag[$key] = [pscustomobject]@{ Type = $Type; Path = $Path; Score = 0; Reasons = (New-Object System.Collections.Generic.List[string]); Extra = $Extra; Size = [long]-1 }
    }
    $item = $Bag[$key]
    $item.Score += $Score
    if ($Reason -and -not $item.Reasons.Contains($Reason)) { $item.Reasons.Add($Reason) }
    if ($Extra -and -not $item.Extra) { $item.Extra = $Extra }
}

function Test-TWUnder([string]$Path, [string]$Parent) {
    if (-not $Path -or -not $Parent) { return $false }
    $p = $Path.TrimEnd('\') + '\'; $q = $Parent.TrimEnd('\') + '\'
    return $p.StartsWith($q, [StringComparison]::OrdinalIgnoreCase)
}

function Find-TWLeftovers {
    param($App, $OtherApps)
    $bag = New-TWLeftoverBag
    if ($App.Kind -eq 'Store') { return @() }

    $name = Get-TWCleanName $App.Name
    $nameKey = Get-TWKey $name
    $pub = Get-TWCleanPublisher $App.Publisher
    $pubKey = Get-TWKey $pub
    $isMicrosoft = $pubKey -like 'microsoft*'
    $installDir = Get-TWAppInstallDir $App
    $nameOk = (Test-TWDistinctive $nameKey) -and -not $isMicrosoft
    $pubOk = (Test-TWDistinctive $pubKey) -and -not $isMicrosoft

    # Thong tin ve ung dung con lai de tranh xoa nham
    $otherLocs = @(); $otherNameKeys = @{}; $otherPubKeys = @{}
    $OtherApps = @($OtherApps | ForEach-Object { $_ })  # @() truc tiep tren List[object] loi trong PS 5.1
    foreach ($o in $OtherApps) {
        if (-not $o) { continue }
        if ($o.RegistryPath -and $o.RegistryPath -eq $App.RegistryPath) { continue }
        if ($o.Kind -eq 'Store') { continue }
        $d = Get-TWAppInstallDir $o
        if ($d) { $otherLocs += $d }
        $otherNameKeys[(Get-TWKey (Get-TWCleanName $o.Name))] = $true
        $pk = Get-TWKey (Get-TWCleanPublisher $o.Publisher); if ($pk) { $otherPubKeys[$pk] = $true }
    }
    # Thu muc dung chung voi ung dung khac thi khong phai bang chung: dich vu, tac vu, loi tat trong do co the cua ung dung kia
    if ($installDir -and @($otherLocs | Where-Object { (Test-TWUnder $_ $installDir) -or (Test-TWUnder $installDir $_) }).Count) { $installDir = $null }
    $pubShared = $pubKey -and $otherPubKeys.ContainsKey($pubKey)

    Set-TWProgress "Quét phần sót: $($App.Name) – thư mục"

    # 1. Khoa go cai dat con sot
    if ($App.RegistryPath -and (Test-Path -LiteralPath ('Registry::' + $App.RegistryPath))) {
        Add-TWEvidence $bag 'Registry' $App.RegistryPath 12 'Mục gỡ cài đặt vẫn còn trong registry'
    }
    # 2. Thu muc cai dat
    if ($installDir -and (Test-Path -LiteralPath $installDir)) {
        # Chi tin chac khi ten thu muc giong ten ung dung, hoac trinh go nam ngay trong do (khong phai thu muc cap 1 cua o dia)
        $leafKey = Get-TWKey (Split-Path -Leaf $installDir)
        $sure = $leafKey -and $nameKey -and ($nameKey.Contains($leafKey) -or $leafKey.Contains($nameKey))
        if (-not $sure -and $installDir -notmatch '^[a-zA-Z]:\\[^\\]+$') {
            $uexe = if ($App.UninstallString -and $App.UninstallString -notmatch '(?i)msiexec') { Expand-TWPath ((Split-TWCommandLine $App.UninstallString)[0]) } else { $null }
            $sure = $uexe -and (Test-TWUnder $uexe $installDir)
        }
        if ($sure) { Add-TWEvidence $bag 'Thư mục' $installDir 10 'Thư mục cài đặt của ứng dụng' }
        else { Add-TWEvidence $bag 'Thư mục' $installDir 6 'Thư mục cài đặt ứng dụng khai báo, tên khác tên ứng dụng – xem kỹ trước khi xóa' }
    }

    # 3. Thu muc trung ten trong cac vi tri du lieu
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:ProgramData, $env:APPDATA, $env:LOCALAPPDATA, (Join-Path $env:LOCALAPPDATA 'Programs')) |
        Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
    if ($nameOk -or $pubOk) {
        foreach ($r in $roots) {
            $dirs = @(); try { $dirs = ([IO.DirectoryInfo]$r).GetDirectories() } catch {}
            foreach ($d in $dirs) {
                if (Test-TWReparsePoint $d) { continue }
                $k = Get-TWKey $d.Name
                if ($nameOk -and $k -eq $nameKey) { Add-TWEvidence $bag 'Thư mục' $d.FullName 6 "Trùng tên ứng dụng ($($d.Name))" }
                elseif ($pubOk -and $k -eq $pubKey) {
                    $subs = @(); try { $subs = $d.GetDirectories() } catch {}
                    foreach ($s in $subs) {
                        if ($nameOk -and (Get-TWKey $s.Name) -eq $nameKey) { Add-TWEvidence $bag 'Thư mục' $s.FullName 8 "Trùng nhà phát hành và tên ($($d.Name)\$($s.Name))" }
                    }
                    if (-not $pubShared) { Add-TWEvidence $bag 'Thư mục' $d.FullName 5 "Thư mục của nhà phát hành ($($d.Name)), không còn ứng dụng nào khác của hãng này" }
                }
                elseif ($nameOk -and $nameKey.Length -ge 6 -and $k.Length -ge 6 -and ($k.StartsWith($nameKey) -or $nameKey.StartsWith($k))) {
                    Add-TWEvidence $bag 'Thư mục' $d.FullName 3 "Gần giống tên ứng dụng ($($d.Name))"
                }
            }
            Invoke-TWPump
        }
    }

    # 4. Registry: Software\<Hang>\<Ten>, Software\<Ten>
    Set-TWProgress "Quét phần sót: $($App.Name) – registry"
    if ($nameOk -or $pubOk) {
        foreach ($sr in @('HKCU:\Software', 'HKLM:\SOFTWARE', 'HKLM:\SOFTWARE\WOW6432Node')) {
            $subs = @(Get-ChildItem -Path $sr -ErrorAction SilentlyContinue)
            foreach ($s in $subs) {
                $k = Get-TWKey $s.PSChildName
                if ($script:TWGenericNames -contains $k) { continue }
                if ($nameOk -and $k -eq $nameKey) { Add-TWEvidence $bag 'Registry' $s.Name 6 "Khóa registry trùng tên ứng dụng" }
                elseif ($pubOk -and $k -eq $pubKey) {
                    $children = @(Get-ChildItem -LiteralPath $s.PSPath -ErrorAction SilentlyContinue)
                    foreach ($c in $children) {
                        if ($nameOk -and (Get-TWKey $c.PSChildName) -eq $nameKey) { Add-TWEvidence $bag 'Registry' $c.Name 8 "Khóa registry của nhà phát hành và tên ứng dụng" }
                    }
                    $others = @($children | Where-Object { (Get-TWKey $_.PSChildName) -ne $nameKey })
                    if (-not $pubShared -and $others.Count -eq 0) { Add-TWEvidence $bag 'Registry' $s.Name 5 "Khóa của nhà phát hành, không còn ứng dụng nào khác" }
                }
            }
        }
    }

    # 5. Loi tat (Start Menu, Desktop)
    Set-TWProgress "Quét phần sót: $($App.Name) – lối tắt"
    $sf = [Environment+SpecialFolder]
    $lnkRoots = @(
        @{ Path = [Environment]::GetFolderPath($sf::Programs); Recurse = $true },
        @{ Path = [Environment]::GetFolderPath($sf::CommonPrograms); Recurse = $true },
        @{ Path = [Environment]::GetFolderPath($sf::Desktop); Recurse = $false },
        @{ Path = [Environment]::GetFolderPath($sf::CommonDesktopDirectory); Recurse = $false }
    )
    foreach ($lr in $lnkRoots) {
        if (-not $lr.Path -or -not (Test-Path -LiteralPath $lr.Path)) { continue }
        foreach ($f in (Get-TWFilesSafe -Root $lr.Path -Pattern '*.lnk' -Recurse $lr.Recurse)) {
            $target = [LAWindows.Native]::LinkTarget($f.FullName)
            $lk = Get-TWKey ([IO.Path]::GetFileNameWithoutExtension($f.Name))
            if ($installDir -and $target -and (Test-TWUnder $target $installDir)) { Add-TWEvidence $bag 'Lối tắt' $f.FullName 10 'Lối tắt trỏ vào thư mục cài đặt' }
            elseif ($nameOk -and $target -and (Test-TWLocalPathMissing $target) -and $lk.Contains($nameKey)) {
                Add-TWEvidence $bag 'Lối tắt' $f.FullName 7 'Lối tắt hỏng trùng tên ứng dụng'
            }
        }
        if ($lr.Recurse -and $nameOk) {
            foreach ($d in @(Get-ChildItem -LiteralPath $lr.Path -Directory -ErrorAction SilentlyContinue)) {
                $dk = Get-TWKey $d.Name
                if ($dk -eq $nameKey -or ($pubOk -and -not $pubShared -and $dk -eq $pubKey)) { Add-TWEvidence $bag 'Thư mục' $d.FullName 6 'Thư mục Start Menu của ứng dụng' }
            }
        }
    }

    # 6. Dich vu, tac vu dinh ky, muc khoi dong tro vao thu muc cai dat
    Set-TWProgress "Quét phần sót: $($App.Name) – dịch vụ, tác vụ, khởi động"
    if ($installDir) {
        foreach ($svc in @(Get-CimInstance Win32_Service -ErrorAction SilentlyContinue)) {
            $exe = Expand-TWPath ((Split-TWCommandLine ([string]$svc.PathName))[0])
            if ($exe -and (Test-TWUnder $exe $installDir)) { Add-TWEvidence $bag 'Dịch vụ' $svc.Name 10 "Dịch vụ chạy từ thư mục cài đặt ($($svc.DisplayName))" }
        }
    }
    foreach ($t in @(Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskPath -notlike '\Microsoft\*' })) {
        foreach ($a in @($t.Actions)) {
            $exe = Expand-TWPath ([string]$a.Execute).Trim('"')
            if (-not $exe) { continue }
            $full = $t.TaskPath + $t.TaskName
            if ($installDir -and (Test-TWUnder $exe $installDir)) { Add-TWEvidence $bag 'Tác vụ' $full 10 'Tác vụ định kỳ chạy từ thư mục cài đặt' $t }
            elseif ($nameOk -and (Get-TWKey $t.TaskName).Contains($nameKey) -and (Test-TWLocalPathMissing $exe)) {
                Add-TWEvidence $bag 'Tác vụ' $full 7 'Tác vụ định kỳ trùng tên, file chạy không còn' $t
            }
        }
    }
    foreach ($rk in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run')) {
        $key = Get-Item -Path $rk -ErrorAction SilentlyContinue
        if (-not $key) { continue }
        foreach ($vn in $key.GetValueNames()) {
            $data = [string]$key.GetValue($vn)
            $exe = Expand-TWPath ((Split-TWCommandLine $data)[0])
            if ($installDir -and $exe -and (Test-TWUnder $exe $installDir)) { Add-TWEvidence $bag 'Khởi động' "$($key.Name)|$vn" 10 'Mục khởi động chạy từ thư mục cài đặt' }
            elseif ($nameOk -and (Get-TWKey $vn).Contains($nameKey) -and (Test-TWLocalPathMissing $exe)) {
                Add-TWEvidence $bag 'Khởi động' "$($key.Name)|$vn" 7 'Mục khởi động trùng tên, file chạy không còn'
            }
        }
    }

    # 7. Loc va tru diem
    $result = New-Object System.Collections.Generic.List[object]
    foreach ($item in $bag.Values) {
        if ($item.Type -in @('Thư mục', 'Lối tắt')) {
            if (-not (Test-Path -LiteralPath $item.Path)) { continue }
            if (Test-TWProtectedPath $item.Path) { continue }
            $usedByOther = $false
            foreach ($ol in $otherLocs) { if ((Test-TWUnder $ol $item.Path) -or (Test-TWUnder $item.Path $ol)) { $usedByOther = $true; break } }
            if ($usedByOther) { continue }
            if ($item.Type -eq 'Thư mục') {
                if ($otherNameKeys.ContainsKey((Get-TWKey (Split-Path -Leaf $item.Path))) -and $item.Score -lt 10) { continue }
                $files = Get-TWFilesSafe -Root $item.Path
                $item.Size = [long]0; $docs = 0; $exes = 0
                foreach ($f in $files) {
                    $item.Size += $f.Length
                    if ($f.Extension -match '(?i)^\.(docx?|docm|xls[xm]?|pptx?|pdf|odt|ods|rtf|csv|jpe?g|heic|raw|cr2|nef|psd|ai|cdr|dwg|dxf|skp|mp3|wav|m4a|mp4|mov|mkv|avi|zip|rar|7z|pst|ost|accdb|mdb|sql|bak)$') { $docs++ }
                    if ($f.Extension -match '(?i)^\.(exe|dll|sys)$') { $exes++ }
                }
                if ($files.Count -eq 0) { $item.Score += 2; $item.Reasons.Add('Thư mục rỗng') }
                if ($docs -gt 0) { $item.Score -= 4; $item.Reasons.Add("CẢNH BÁO: chứa $docs file tài liệu/ảnh – kiểm tra kỹ") }
                if ($exes -gt 0 -and $item.Score -lt 10) { $item.Score -= 1; $item.Reasons.Add("Còn $exes file chương trình") }
            }
        }
        if ($item.Type -eq 'Registry') {
            $leaf = Split-Path -Leaf $item.Path
            if ($otherNameKeys.ContainsKey((Get-TWKey $leaf)) -and $item.Score -lt 10) { continue }
        }
        $level = if ($item.Score -ge 8) { 'Cao' } elseif ($item.Score -ge 5) { 'Trung bình' } else { 'Thấp' }
        $result.Add([pscustomobject]@{
            Type = $item.Type; Path = $item.Path; Score = $item.Score; Level = $level; Reason = ($item.Reasons -join '; ')
            Size = $item.Size; Selected = ($item.Score -ge 8 -and -not @($item.Reasons | Where-Object { $_ -like 'CẢNH BÁO*' }).Count); Extra = $item.Extra; AppName = $App.Name
        })
    }
    # Bo cac muc nam ben trong mot thu muc/khoa cha da co trong danh sach, nhung chi khi muc cha tin cay khong kem hon
    # (tranh truong hop thu muc cai dat "Cao" bi thu muc nha phat hanh "Thap" che mat).
    $final = New-Object System.Collections.Generic.List[object]
    foreach ($r in ($result | Sort-Object { $_.Path.Length })) {
        $inside = $false
        foreach ($f in $final) {
            if ($r.Type -in @('Thư mục', 'Registry', 'Lối tắt') -and $f.Type -in @('Thư mục', 'Registry') -and $f.Score -ge $r.Score -and (Test-TWUnder $r.Path $f.Path)) { $inside = $true; break }
        }
        if (-not $inside) { $final.Add($r) }
    }
    return @($final | Sort-Object -Property @{ Expression = 'Score'; Descending = $true }, Path)
}

# Xoa mot muc phan sot. File/thu muc -> Thung rac; registry/dich vu/tac vu -> sao luu truoc khi xoa.
function Remove-TWLeftover($Item) {
    try {
        switch ($Item.Type) {
            { $_ -in @('Thư mục', 'Lối tắt') } {
                if (Test-TWProtectedPath $Item.Path) { throw "Đường dẫn được bảo vệ: $($Item.Path)" }
                if (Remove-TWToRecycleBin $Item.Path) { Write-TWLog "Đã chuyển vào Thùng rác: $($Item.Path)" 'OK'; return $true }
                return $false
            }
            'Registry' {
                $ps = 'Registry::' + $Item.Path
                if (-not (Test-Path -LiteralPath $ps)) { return $true }
                $leaf = Get-TWKey (Split-Path -Leaf $Item.Path)
                if ($script:TWGenericNames -contains $leaf -or $Item.Path -match '(?i)^HKEY_(LOCAL_MACHINE|CURRENT_USER)\\SOFTWARE$') { throw 'Khóa registry được bảo vệ' }
                if (-not (Backup-TWRegistryKey -Path $Item.Path -Label ('leftover_' + (Split-Path -Leaf $Item.Path)))) { throw 'Không sao lưu được nên không xóa' }
                Remove-Item -LiteralPath $ps -Recurse -Force -ErrorAction Stop
                Write-TWLog "Đã xóa khóa registry: $($Item.Path)" 'OK'; return $true
            }
            'Khởi động' {
                $parts = $Item.Path -split '\|', 2
                if (-not (Backup-TWRegistryKey -Path $parts[0] -Label 'run')) { throw 'Không sao lưu được nên không xóa' }
                Remove-ItemProperty -LiteralPath ('Registry::' + $parts[0]) -Name $parts[1] -ErrorAction Stop
                Write-TWLog "Đã xóa mục khởi động: $($parts[1])" 'OK'; return $true
            }
            'Dịch vụ' {
                $svcKey = "HKLM\SYSTEM\CurrentControlSet\Services\$($Item.Path)"
                if (-not (Backup-TWRegistryKey -Path $svcKey -Label ('service_' + $Item.Path))) { throw 'Không sao lưu được nên không xóa' }
                & sc.exe stop $Item.Path | Out-Null
                $o = (& sc.exe delete $Item.Path) -join ' '
                if ($LASTEXITCODE -ne 0) { throw "sc delete: $($o.Trim())" }
                Write-TWLog "Đã xóa dịch vụ: $($Item.Path)" 'OK'; return $true
            }
            'Tác vụ' {
                $t = $Item.Extra
                if (-not $t) { $leaf = Split-Path -Leaf $Item.Path; $t = Get-ScheduledTask -TaskName $leaf -ErrorAction Stop | Select-Object -First 1 }
                $xmlFile = Join-Path (Join-Path $script:TWDataDir 'backups') ('{0:yyyyMMdd_HHmmss}_task_{1}.xml' -f (Get-Date), ($t.TaskName -replace '[^\w\-\.]', '_'))
                $xml = [string](Export-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -ErrorAction Stop)
                if (-not $xml) { throw 'Không sao lưu được nên không xóa' }
                Set-Content -LiteralPath $xmlFile -Value $xml -Encoding Unicode -ErrorAction Stop
                Unregister-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -Confirm:$false -ErrorAction Stop
                Write-TWLog "Đã xóa tác vụ định kỳ: $($Item.Path) (sao lưu: $xmlFile)" 'OK'; return $true
            }
        }
    } catch {
        Write-TWLog "Không xóa được $($Item.Type) $($Item.Path): $($_.Exception.Message)" 'ERROR'
        return $false
    }
    return $false
}
