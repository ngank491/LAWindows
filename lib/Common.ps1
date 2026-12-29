# LAWindows - Common helpers (khong phu thuoc giao dien)
# Dot-source file nay truoc cac module khac.

$script:TWRoot = Split-Path -Parent $PSScriptRoot
if ($env:LAWINDOWS_DATADIR) { $script:TWDataDir = $env:LAWINDOWS_DATADIR } else { $script:TWDataDir = Join-Path $env:LOCALAPPDATA 'LAWindows' }
$script:TWLogFile = $null
$script:TWLogHandler = $null      # scriptblock (line, level) - giao dien gan vao
$script:TWPumpHandler = $null     # scriptblock () - giu giao dien khong bi treo
$script:TWProgressHandler = $null # scriptblock (text, percent)
$script:TWInteractive = $false    # true khi co giao dien: Windows duoc phep hoi truoc khi xoa vinh vien file qua lon

# Phan loi C# (lib\Core.cs). Ban phat hanh co san bin\LAWindows.Core.<ma>.dll da bien dich -> mo nhanh;
# neu khong co (vd sua Core.cs) thi bien dich tam trong bo nho.
function Import-TWCore {
    if ('LAWindows.CleanScanJob' -as [type]) { return }
    $src = Join-Path $PSScriptRoot 'Core.cs'
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $hash = ([BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($src))) -replace '-', '').Substring(0, 12) } finally { $sha.Dispose() }
    $script:TWCoreHash = $hash
    $dll = Join-Path $script:TWRoot "bin\LAWindows.Core.$hash.dll"
    if (Test-Path -LiteralPath $dll) { Add-Type -Path $dll; $script:TWCoreMode = 'dll'; return }
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml
    $wpf = @(foreach ($n in 'PresentationFramework', 'PresentationCore', 'WindowsBase', 'System.Xaml') { ([Reflection.Assembly]::LoadWithPartialName($n)).Location })
    Add-Type -TypeDefinition ([IO.File]::ReadAllText($src)) -ReferencedAssemblies (@('System', 'System.Core', 'System.Xml') + $wpf)
    $script:TWCoreMode = 'compiled'
}
Import-TWCore

# ===== Ngon ngu =====
# Cai dat 'lang': auto (theo ngon ngu Windows) | vi | en. Bien moi truong LAWINDOWS_LANG de kiem thu.
# Ngon ngu: mac dinh tieng Viet; chi dung tieng Anh khi nguoi dung chon (nut VI/EN o thanh ben hoac trang Gioi thieu)
function Get-TWLangSetting {
    $f = Join-Path $script:TWDataDir 'settings.json'
    $v = ''
    if (Test-Path -LiteralPath $f) { try { $v = [string]((Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json).lang) } catch {} }
    if ($v -ne 'en') { $v = 'vi' }
    return $v
}
function Get-TWLang {
    if ($env:LAWINDOWS_LANG -in 'vi', 'en') { return $env:LAWINDOWS_LANG }
    return (Get-TWLangSetting)
}
function Initialize-TWLanguage([string]$Lang = (Get-TWLang)) {
    $script:TWLang = $Lang
    [LAWindows.I18n]::Clear()
    [LAWindows.I18n]::On = $false
    if ($Lang -ne 'en') { return }
    $file = Join-Path $script:TWRoot "data\lang\$Lang.json"
    if (-not (Test-Path -LiteralPath $file)) { return }
    try {
        if ([LAWindows.I18n]::LoadFile($file) -gt 0) { [LAWindows.I18n]::On = $true }
        if ($env:LAWINDOWS_I18N_QA) { [LAWindows.I18n]::Track = $true }
    } catch {}
}
# Dich chuoi hien thi (giu nguyen neu khong phai chuoi hoac dang dung tieng Viet)
function TT($Value) {
    if ($Value -is [string] -and [LAWindows.I18n]::On) { return [LAWindows.I18n]::T($Value) }
    return $Value
}
Initialize-TWLanguage

function Initialize-TWEnvironment {
    # Doi ten TidyWin -> LAWindows: chep du lieu cu (sao luu .reg, nhat ky, cai dat) sang thu muc moi mot lan.
    $legacy = Join-Path $env:LOCALAPPDATA 'TidyWin'
    if (-not $env:LAWINDOWS_DATADIR -and -not (Test-Path -LiteralPath $script:TWDataDir) -and (Test-Path -LiteralPath $legacy)) {
        try { Copy-Item -LiteralPath $legacy -Destination $script:TWDataDir -Recurse -Force -ErrorAction Stop; $script:TWMigratedData = $true } catch {}
    }
    foreach ($d in @($script:TWDataDir, (Join-Path $script:TWDataDir 'logs'), (Join-Path $script:TWDataDir 'backups'))) {
        if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
    }
    $script:TWLogFile = Join-Path $script:TWDataDir ('logs\LAWindows_{0:yyyyMMdd}.log' -f (Get-Date))
    Remove-TWOldLogs (Join-Path $script:TWDataDir 'logs')
    $script:TWProtectedSelf = Get-TWProtectedPaths -Kind Self
    $script:TWProtectedContents = Get-TWProtectedPaths -Kind Contents
}

# Nhat ky cua chinh LAWindows qua 90 ngay thi xoa (chi file dung ten LAWindows tao ra)
function Remove-TWOldLogs([string]$Dir, [int]$Days = 90) {
    $limit = (Get-Date).AddDays(-$Days)
    foreach ($f in @(Get-ChildItem -LiteralPath $Dir -File -ErrorAction SilentlyContinue)) {
        if ($f.Name -match '^((LAWindows|TidyWin)_\d{8}\.log|winget_\w[\w\.\-]*\.(log|txt))$' -and $f.LastWriteTime -lt $limit) { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue }
    }
}

# Ghi ra file tam roi thay the mot lan, giu ban truoc lam .bak: mat dien giua chung khong lam hong file
function Write-TWTextSafe([string]$Path, [string]$Text, [bool]$Bom = $false) {
    $tmp = "$Path.tmp"
    [IO.File]::WriteAllText($tmp, $Text, (New-Object Text.UTF8Encoding $Bom))
    if (Test-Path -LiteralPath $Path) { [IO.File]::Replace($tmp, $Path, "$Path.bak") } else { [IO.File]::Move($tmp, $Path) }
}
# Doc file JSON; file chinh hong thi doc ban .bak. Khong doc duoc ca hai: $null
function Read-TWJsonSafe([string]$Path) {
    foreach ($f in $Path, "$Path.bak") {
        if (-not (Test-Path -LiteralPath $f)) { continue }
        try { $o = Get-Content -LiteralPath $f -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json; if ($null -ne $o) { return $o } } catch {}
        Write-TWLog "Không đọc được $f" 'WARN'
    }
    return $null
}

function Write-TWLog {
    param([string]$Message, [ValidateSet('INFO', 'WARN', 'ERROR', 'OK')][string]$Level = 'INFO')
    $line = '{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}' -f (Get-Date), $Level, (TT $Message)
    if ($script:TWLogFile) { try { Add-Content -LiteralPath $script:TWLogFile -Value $line -Encoding UTF8 } catch {} }
    if ($script:TWLogHandler) { try { & $script:TWLogHandler $line $Level } catch {} }
}

function Invoke-TWPump { if ($script:TWPumpHandler) { try { & $script:TWPumpHandler } catch {} } }

function Set-TWProgress {
    param([string]$Text, [double]$Percent = -1)
    if ($script:TWProgressHandler) { try { & $script:TWProgressHandler (TT $Text) $Percent } catch {} }
    Invoke-TWPump
}

function Format-TWSize([double]$Bytes) { return [LAWindows.TWRow]::FormatSize([long]$Bytes) }

function Test-TWAdmin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return (New-Object Security.Principal.WindowsPrincipal $id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-TWWindowsBuild {
    try { return [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop).CurrentBuildNumber } catch { return 0 }
}

function Get-TWWindowsCaption {
    try {
        $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
        $name = $cv.ProductName
        if ((Get-TWWindowsBuild) -ge 22000) { $name = $name -replace 'Windows 10', 'Windows 11' }
        return ('{0} {1} (build {2}.{3})' -f $name, $cv.DisplayVersion, $cv.CurrentBuildNumber, $cv.UBR)
    } catch { return 'Windows' }
}

function Expand-TWPath([string]$Path) {
    $p = [Environment]::ExpandEnvironmentVariables($Path)
    if ($p -match '%') { return $null }
    return $p
}

# Kind Self: khong bao gio xoa chinh thu muc nay (dung cho phan sot / thu muc rong).
# Kind Contents: khong bao gio don noi dung ben trong (dung cho bo don rac).
function Get-TWProtectedPaths {
    param([ValidateSet('Self', 'Contents')][string]$Kind)
    $sf = [Environment+SpecialFolder]
    $contents = @(
        "$env:SystemDrive\", $env:WINDIR, "$env:WINDIR\System32", "$env:WINDIR\SysWOW64", $env:ProgramFiles, ${env:ProgramFiles(x86)},
        $env:ProgramData, "$env:SystemDrive\Users", $env:USERPROFILE, $env:APPDATA, $env:LOCALAPPDATA, $env:PUBLIC,
        [Environment]::GetFolderPath($sf::Desktop), [Environment]::GetFolderPath($sf::MyDocuments),
        [Environment]::GetFolderPath($sf::MyPictures), [Environment]::GetFolderPath($sf::MyMusic), [Environment]::GetFolderPath($sf::MyVideos),
        (Join-Path $env:USERPROFILE 'Downloads'), (Join-Path $env:USERPROFILE 'OneDrive')
    )
    $self = $contents + @(
        $env:CommonProgramFiles, ${env:CommonProgramFiles(x86)}, (Join-Path $env:LOCALAPPDATA 'Programs'), (Join-Path $env:LOCALAPPDATA 'Temp'),
        (Join-Path $env:LOCALAPPDATA 'Packages'), (Join-Path $env:LOCALAPPDATA 'Microsoft'), (Join-Path $env:APPDATA 'Microsoft'),
        (Join-Path $env:ProgramData 'Microsoft'), (Join-Path $env:ProgramData 'Packages'), (Join-Path $env:USERPROFILE 'AppData'),
        [Environment]::GetFolderPath($sf::StartMenu), [Environment]::GetFolderPath($sf::CommonStartMenu),
        [Environment]::GetFolderPath($sf::Programs), [Environment]::GetFolderPath($sf::CommonPrograms),
        [Environment]::GetFolderPath($sf::Startup), [Environment]::GetFolderPath($sf::CommonStartup),
        [Environment]::GetFolderPath($sf::CommonDesktopDirectory), [Environment]::GetFolderPath($sf::CommonDocuments),
        (Join-Path $env:ProgramFiles 'WindowsApps'), (Join-Path $env:ProgramFiles 'Windows Defender'), (Join-Path $env:ProgramFiles 'Common Files')
    )
    $list = if ($Kind -eq 'Self') { $self } else { $contents }
    return @($list | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\').ToLowerInvariant() } | Select-Object -Unique)
}

function Test-TWProtectedPath {
    param([string]$Path, [switch]$ForContents)
    if ([string]::IsNullOrWhiteSpace($Path)) { return $true }
    try { $p = [IO.Path]::GetFullPath($Path).TrimEnd('\').ToLowerInvariant() } catch { return $true }
    if ($p.Length -le 3) { return $true } # o dia goc
    $list = if ($ForContents) { $script:TWProtectedContents } else { $script:TWProtectedSelf }
    if (-not $list) { $list = Get-TWProtectedPaths -Kind ($(if ($ForContents) { 'Contents' } else { 'Self' })) }
    if ($list -contains $p) { return $true }
    if (-not $ForContents) {
        # Thu muc chua nhieu phan mem o bat ky o dia nao
        if ($p -match '^[a-z]:\\(program files( \(x86\))?|programs?|apps?|applications|software|soft|ph.n m.m|games?|tools?|portable|users|downloads?|setup)$') { return $true }
        $win = $env:WINDIR.TrimEnd('\').ToLowerInvariant()
        if ($p.StartsWith($win + '\')) { return $true }
    }
    return $false
}

# Junction / symlink (tro sang noi khac). Thu muc OneDrive cung co co ReparsePoint nhung khong tinh.
function Test-TWReparsePoint($Item) {
    if (-not ($Item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $false }
    return [LAWindows.FS]::IsLink([string]$Item.FullName)
}

# Chi ket luan "khong con" khi duong dan nam tren o cung co dinh dang san sang (khong phai USB rut ra, o mang, o BitLocker dang khoa).
function Test-TWLocalPathMissing([string]$Target) {
    if (-not $Target) { return $false }
    $t = [Environment]::ExpandEnvironmentVariables($Target.Trim().Trim('"'))
    if ($t -notmatch '^[a-zA-Z]:\\' -or $t.Contains('?')) { return $false }       # URL, shell:, \\may-khac\... -> khong ket luan
    try { $drive = New-Object IO.DriveInfo ($t.Substring(0, 1)) } catch { return $false }
    if (-not $drive.IsReady -or $drive.DriveType -ne [IO.DriveType]::Fixed) { return $false }
    return -not (Test-Path -LiteralPath $t)
}

# Duyet file an toan: khong di theo junction/symlink, bo qua thu muc khong co quyen. Tra ve FileEntry (giong FileInfo).
function Get-TWFilesSafe {
    param([string]$Root, [string]$Pattern = '*', [bool]$Recurse = $true)
    if (-not [IO.Directory]::Exists($Root) -or (Test-TWReparsePoint (New-Object IO.DirectoryInfo $Root))) { return , (New-Object 'System.Collections.Generic.List[LAWindows.FileEntry]') }
    return , ([LAWindows.FileListJob]::List($Root, $Pattern, $Recurse))
}
function Get-TWFolderSize {
    param([string]$Path)
    if (Test-Path -LiteralPath $Path -PathType Leaf) { $fi = New-Object IO.FileInfo $Path; return @{ Bytes = $fi.Length; Count = 1 } }
    $r = [LAWindows.SizeJob]::Measure($Path)
    return @{ Bytes = $r[0]; Count = $r[1] }
}

# Chay tac vu nen (LAWindows.Job), giu giao dien muot, cho phep bam Dung. $OnTick nhan job de cap nhat tien do.
# Chay mot doan PowerShell cham (WMI, DISM, winget...) o runspace rieng de giao dien khong bi do.
# Doan script dung $args de nhan tham so; -Functions: ten cac ham can mang theo.
function Invoke-TWBackground {
    param([scriptblock]$Script, [object[]]$Arguments = @(), [string[]]$Functions = @(), [string]$Status = '')
    $defs = foreach ($f in $Functions) { "function $f {`n$((Get-Command $f -CommandType Function).Definition)`n}" }
    $ps = [powershell]::Create(); $abandon = $false
    try {
        [void]$ps.AddScript((($defs -join "`n") + "`n" + $Script.ToString()))
        foreach ($a in $Arguments) { [void]$ps.AddArgument($a) }
        $h = $ps.BeginInvoke()
        while (-not $h.AsyncWaitHandle.WaitOne(50)) {
            if ($script:TWCancel) {
                # Cho doan script dung han (khoi 'finally' cua no con bat lai dich vu, xin lai IP...) ma giao dien van song.
                # Dispose ngay luc nay se lam cua so do cho den khi no dung.
                $stop = $ps.BeginStop($null, $null); $sw = [Diagnostics.Stopwatch]::StartNew()
                while (-not $stop.AsyncWaitHandle.WaitOne(50) -and $sw.Elapsed.TotalSeconds -lt 45) { Set-TWProgress 'Đang dừng…' }
                $abandon = -not $stop.IsCompleted
                return @()
            }
            if ($Status) { Set-TWProgress $Status } else { Invoke-TWPump }
        }
        $res = $ps.EndInvoke($h)
        foreach ($e in $ps.Streams.Error) { Write-TWLog ("Lỗi nền: " + $e.Exception.Message) 'WARN' }
        return @($res | ForEach-Object { $_ })
    } finally { if (-not $abandon) { $ps.Dispose() } }
}

function Wait-TWJob {
    param($Job, [scriptblock]$OnTick)
    [void]$Job.Start()
    $tick = [Diagnostics.Stopwatch]::StartNew()
    while (-not $Job.Wait(50)) {
        if ($script:TWCancel) { $Job.Cancel = $true }
        if ($OnTick -and $tick.ElapsedMilliseconds -ge 150) { $tick.Restart(); try { & $OnTick $Job } catch {} }
        Invoke-TWPump
    }
    if ($Job.Error) { throw $Job.Error }
}

# Thung rac cua o dia co chua noi muc nay khong. Dung khi chay khong co nguoi xem (CLI, lich): Windows se xoa vinh vien neu khong vua.
function Test-TWRecycleBinFits([string]$Path) {
    try {
        $full = [IO.Path]::GetFullPath($Path)
        if ($full -notmatch '^[a-zA-Z]:\\') { return $false }
        $drive = New-Object IO.DriveInfo ($full.Substring(0, 1))
        if ($drive.DriveType -ne [IO.DriveType]::Fixed) { return $false }
        $cap = [long]($drive.TotalSize * 0.05)
        $vol = Get-CimInstance Win32_Volume -Filter "DriveLetter='$($full.Substring(0, 2))'" -ErrorAction Stop | Select-Object -First 1
        if ([string]$vol.DeviceID -match '\{[0-9a-fA-F-]+\}') {
            $k = Get-ItemProperty -LiteralPath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\BitBucket\Volume\$($Matches[0])" -ErrorAction SilentlyContinue
            if ($k.NukeOnDelete -eq 1) { return $false }
            if ($k.MaxCapacity) { $cap = [long]$k.MaxCapacity * 1MB }
        }
        return ((Get-TWFolderSize $full).Bytes -lt $cap)
    } catch { return $false }
}

function Remove-TWToRecycleBin {
    param([string]$Path, [switch]$WarnIfPermanent)
    if (-not (Test-Path -LiteralPath $Path)) { return $true }
    if (-not $WarnIfPermanent -and -not $script:TWInteractive -and -not (Test-TWRecycleBinFits $Path)) {
        Write-TWLog "Bỏ qua vì Thùng rác không chứa nổi (Windows sẽ xóa vĩnh viễn): $Path" 'WARN'
        return $false
    }
    $rc = [LAWindows.Native]::Recycle($Path, ([bool]$WarnIfPermanent -or [bool]$script:TWInteractive))
    if ($rc -ne 0 -or (Test-Path -LiteralPath $Path)) {
        Write-TWLog "Không chuyển được vào Thùng rác (mã $rc): $Path" 'WARN'
        return $false
    }
    return $true
}

# ---------- Registry ----------
function ConvertTo-TWRegExePath([string]$Path) {
    $p = $Path -replace '^.*Registry::', ''
    $p = $p -replace '^HKEY_LOCAL_MACHINE', 'HKLM' -replace '^HKEY_CURRENT_USER', 'HKCU' -replace '^HKEY_CLASSES_ROOT', 'HKCR' -replace '^HKEY_USERS', 'HKU'
    $p = $p -replace '^(HKLM|HKCU|HKCR|HKU):\\?', '$1\'
    return $p.TrimEnd('\')
}

function ConvertTo-TWPSRegPath([string]$Path) {
    $p = ConvertTo-TWRegExePath $Path
    return ($p -replace '^(HKLM|HKCU|HKCR|HKU)\\', '$1:\' -replace '^HKCR:', 'Registry::HKEY_CLASSES_ROOT' -replace '^HKU:', 'Registry::HKEY_USERS')
}

function Backup-TWRegistryKey {
    param([string]$Path, [string]$Label = 'registry')
    $regPath = ConvertTo-TWRegExePath $Path
    $safe = ($Label -replace '[^\w\-\.]', '_')
    if ($safe.Length -gt 60) { $safe = $safe.Substring(0, 60) }
    $file = Join-Path (Join-Path $script:TWDataDir 'backups') ('{0:yyyyMMdd_HHmmss_fff}_{1}.reg' -f (Get-Date), $safe)
    $null = & reg.exe export $regPath $file /y 2>&1
    if ($LASTEXITCODE -eq 0) { Write-TWLog "Đã sao lưu registry: $regPath -> $file"; return $file }
    Write-TWLog "Không sao lưu được registry: $regPath" 'WARN'
    return $null
}

# ---------- Diem khoi phuc ----------
function New-TWRestorePoint {
    param([string]$Description = 'LAWindows')
    $key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
    $old = $null
    try { $old = (Get-ItemProperty -Path $key -Name SystemRestorePointCreationFrequency -ErrorAction Stop).SystemRestorePointCreationFrequency } catch {}
    try {
        # Windows mac dinh chi cho tao 1 diem khoi phuc / 24h; tam bo gioi han roi tra lai nhu cu.
        Set-ItemProperty -Path $key -Name SystemRestorePointCreationFrequency -Value 0 -Type DWord -ErrorAction SilentlyContinue
        $r = @(Invoke-TWBackground -Script { try { Checkpoint-Computer -Description $args[0] -RestorePointType MODIFY_SETTINGS -ErrorAction Stop -WarningAction SilentlyContinue; 'ok' } catch { $_.Exception.Message } } -Arguments @($Description))
        if ($r -notcontains 'ok') { throw $(if ($r) { [string]$r[-1] } else { 'Đã dừng' }) }
        Write-TWLog "Đã tạo điểm khôi phục: $Description" 'OK'
        return $true
    } catch {
        Write-TWLog ("Không tạo được điểm khôi phục (có thể System Protection đang tắt ở ổ C:): " + $_.Exception.Message) 'WARN'
        return $false
    } finally {
        if ($null -ne $old) { Set-ItemProperty -Path $key -Name SystemRestorePointCreationFrequency -Value $old -Type DWord -ErrorAction SilentlyContinue }
        else { Remove-ItemProperty -Path $key -Name SystemRestorePointCreationFrequency -ErrorAction SilentlyContinue }
    }
}

# ---------- Luu trang thai (gia tri goc truoc khi tinh chinh) ----------
function Get-TWStatePath { return (Join-Path $script:TWDataDir 'tweak-state.json') }

function Read-TWState {
    $h = @{}
    # File chinh hong (mat dien luc dang ghi) thi doc ban truoc do
    foreach ($f in (Get-TWStatePath), ((Get-TWStatePath) + '.bak')) {
        if (-not (Test-Path -LiteralPath $f)) { continue }
        try {
            $obj = Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -eq $obj) { throw 'empty' }
            foreach ($p in $obj.PSObject.Properties) { $h[$p.Name] = $p.Value }
            return $h
        } catch { $h = @{}; Write-TWLog "Không đọc được file trạng thái: $f" 'WARN' }
    }
    return $h
}

function Save-TWState([hashtable]$State) {
    $f = Get-TWStatePath
    $obj = New-Object PSObject
    foreach ($k in $State.Keys) { $obj | Add-Member -NotePropertyName $k -NotePropertyValue $State[$k] }
    Write-TWTextSafe $f ([string]($obj | ConvertTo-Json -Depth 6)) $true
}

function Import-TWJson([string]$RelativePath) {
    $file = Join-Path $script:TWRoot $RelativePath
    return (Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json)
}

function Start-TWConsole {
    param([string]$Title, [string]$Command, [switch]$PowerShell)
    Write-TWLog "Chạy: $Command"
    if ($PowerShell) {
        $full = "`$host.UI.RawUI.WindowTitle = '$Title'; $Command; Write-Host ''; Write-Host 'Xong. Nhan Enter de dong.' -ForegroundColor Green; [void](Read-Host)"
        Start-Process powershell.exe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $full)
    } else {
        Start-Process cmd.exe -ArgumentList "/c title $Title & $Command & echo. & echo Xong. & pause"
    }
}
