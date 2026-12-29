# Kiem thu LAWindows khong can giao dien.
# - Cac ham tren may that chi DOC (quet, liet ke), khong xoa/doi gi.
# - Cac ham co ghi/xoa duoc thu trong thu muc va khoa registry gia lap (sandbox), roi don sach.
param([switch]$Verbose)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$sandbox = Join-Path ([IO.Path]::GetTempPath()) ('LAWindowsTest_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $sandbox | Out-Null
$env:LAWINDOWS_DATADIR = Join-Path $sandbox 'data'
$env:LAWINDOWS_LANG = 'vi'   # kiem thu tren giao dien tieng Viet (bo dich co kiem thu rieng)

. "$root\lib\Common.ps1"
. "$root\lib\Cleaner.ps1"
. "$root\lib\Uninstaller.ps1"
. "$root\lib\Install.ps1"
. "$root\lib\Startup.ps1"
. "$root\lib\Tweaks.ps1"
. "$root\lib\DiskUsage.ps1"
. "$root\lib\Duplicates.ps1"
. "$root\lib\AppInstaller.ps1"
. "$root\lib\Profile.ps1"
. "$root\lib\Schedule.ps1"
. "$root\lib\Updates.ps1"
. "$root\lib\Drivers.ps1"
. "$root\lib\Broken.ps1"
. "$root\lib\SysInfo.ps1"
. "$root\lib\Updater.ps1"
. "$root\lib\Processes.ps1"
. "$root\lib\Services.ps1"
. "$root\lib\QuickFix.ps1"
. "$root\lib\PrinterFix.ps1"
. "$root\lib\Health.ps1"
. "$root\lib\Projects.ps1"
. "$root\lib\Dashboard.ps1"
. "$root\lib\Network.ps1"
. "$root\lib\PrinterTools.ps1"
. "$root\lib\Backup.ps1"
. "$root\lib\Presets.ps1"
. "$root\lib\Setup.ps1"
. "$root\lib\DirectInstall.ps1"
. "$root\lib\Prereqs.ps1"
. "$root\lib\Stats.ps1"
Initialize-TWEnvironment

$script:pass = 0; $script:fail = 0
function Check([string]$Name, [scriptblock]$Test) {
    try {
        $r = & $Test
        if ($r -eq $false) { throw 'tra ve false' }
        $script:pass++; Write-Host "[PASS] $Name" -ForegroundColor Green
        if ($Verbose -and $null -ne $r -and $r -ne $true) { Write-Host "       $r" -ForegroundColor DarkGray }
    } catch { $script:fail++; Write-Host "[FAIL] $Name :: $($_.Exception.Message)" -ForegroundColor Red }
}

Write-Host "Windows: $(Get-TWWindowsCaption) | Admin: $(Test-TWAdmin)"

# ---------- Common ----------
Check 'Bao ve duong dan he thong' {
    (Test-TWProtectedPath 'C:\') -and (Test-TWProtectedPath $env:WINDIR) -and (Test-TWProtectedPath "$env:WINDIR\Temp") -and
    (Test-TWProtectedPath $env:ProgramFiles) -and (Test-TWProtectedPath $env:APPDATA) -and -not (Test-TWProtectedPath "$env:ProgramFiles\SomeApp") -and
    (Test-TWProtectedPath $env:USERPROFILE -ForContents) -and -not (Test-TWProtectedPath "$env:WINDIR\Temp" -ForContents)
}
Check 'Chuyen doi duong dan registry' {
    ((ConvertTo-TWRegExePath 'HKCU:\Software\X') -eq 'HKCU\Software\X') -and
    ((ConvertTo-TWRegExePath 'Microsoft.PowerShell.Core\Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Y') -eq 'HKLM\SOFTWARE\Y')
}
Check 'Thung rac: doc dung luong' { $q = [LAWindows.Native]::QueryRecycleBin(); "$(Format-TWSize $q[0]) / $($q[1]) muc" }

# ---------- Cleaner: quet that (chi doc) ----------
Check 'Doc dinh nghia bo don rac' { $d = Get-TWCleanerDefinitions; if ($d.Count -lt 10) { throw "chi co $($d.Count)" }; "$($d.Count) muc" }
Check 'Quet tat ca muc don rac (chi doc)' {
    $lines = @()
    foreach ($c in (Get-TWCleanerDefinitions)) {
        $s = Invoke-TWCleanerScan $c
        $lines += ('{0,-45} {1,10} {2,7} file {3}' -f $c.name, (Format-TWSize $s.Bytes), $s.Count, $s.Note)
    }
    $lines | ForEach-Object { Write-Host "       $_" -ForegroundColor DarkGray }
    $true
}

# ---------- Cleaner: xoa trong sandbox ----------
Check 'Don rac trong sandbox: chi xoa file cu, giu file moi, khong di theo junction' {
    $box = Join-Path $sandbox 'clean'; $outside = Join-Path $sandbox 'outside'
    New-Item -ItemType Directory -Path "$box\sub\deep", $outside -Force | Out-Null
    'old' | Set-Content "$box\old.tmp"; 'old2' | Set-Content "$box\sub\deep\old2.tmp"; 'new' | Set-Content "$box\new.tmp"
    'keep' | Set-Content "$outside\important.txt"
    (Get-Item "$box\old.tmp").LastWriteTime = (Get-Date).AddDays(-3)
    (Get-Item "$box\sub\deep\old2.tmp").LastWriteTime = (Get-Date).AddDays(-3)
    # thu muc rong chi bi xoa khi du cu (thu muc moi tao duoc giu)
    foreach ($d in "$box\sub\deep", "$box\sub") { (Get-Item $d).LastWriteTime = (Get-Date).AddDays(-3) }
    cmd /c mklink /J "$box\link" "$outside" | Out-Null
    $def = [pscustomobject]@{ id = 't'; name = 'test'; targets = @([pscustomobject]@{ path = $box; minAgeHours = 24 }) }
    $scan = Invoke-TWCleanerScan $def
    if ($scan.Count -ne 2) { throw "quet ra $($scan.Count) file, mong doi 2" }
    $res = Invoke-TWCleanerClean $def $scan
    if (Test-Path "$box\old.tmp") { throw 'file cu chua bi xoa' }
    if (-not (Test-Path "$box\new.tmp")) { throw 'file moi bi xoa nham' }
    if (-not (Test-Path "$outside\important.txt")) { throw 'xoa xuyen qua junction!' }
    if (Test-Path "$box\sub\deep") { throw 'thu muc rong chua duoc don' }
    if (-not (Test-Path $box)) { throw 'thu muc goc bi xoa' }
    "xoa $($res.Deleted) file, giai phong $(Format-TWSize $res.Freed)"
}
Check 'Tu choi don noi dung thu muc duoc bao ve' {
    $def = [pscustomobject]@{ id = 'p'; name = 'protected'; targets = @([pscustomobject]@{ path = '%USERPROFILE%' }) }
    $scan = Invoke-TWCleanerScan $def
    $scan.Count -eq 0
}

# ---------- Uninstaller (chi doc) ----------
Check 'Chuan hoa ten ung dung' {
    $a = Get-TWCleanName '7-Zip 23.01 (x64)'; $b = Get-TWCleanName 'Notepad++ (64-bit x64)'; $c = Get-TWCleanPublisher 'Google LLC'; $d = Get-TWCleanPublisher 'Igor Pavlov'
    if ($a -ne '7-Zip' -or $b -ne 'Notepad++' -or $c -ne 'Google' -or $d -ne 'Igor Pavlov') { throw "$a | $b | $c | $d" }
    $true
}
Check 'Tach dong lenh go' {
    $x = Split-TWCommandLine '"C:\Program Files\App\unins000.exe" /x'; $y = Split-TWCommandLine 'C:\Program Files\App 2\uninstall.exe /S'
    ($x[0] -eq 'C:\Program Files\App\unins000.exe') -and ($x[1] -eq '/x') -and ($y[0] -eq 'C:\Program Files\App 2\uninstall.exe') -and ($y[1] -eq '/S')
}
$script:apps = $null
Check 'Liet ke ung dung da cai (Win32 + Store)' {
    $script:apps = Get-TWInstalledApps -IncludeStore
    $w = @($script:apps | Where-Object Kind -eq 'Win32'); $s = @($script:apps | Where-Object Kind -eq 'Store')
    $o = @($script:apps | Where-Object Orphaned)
    if ($w.Count -lt 1) { throw 'khong thay ung dung Win32 nao' }
    "$($w.Count) Win32, $($s.Count) Store, $($o.Count) muc hong; loai: " + (($w | Group-Object InstallerType | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ', ')
}
Check 'Lenh go im lang duoc sinh dung (khong chay)' {
    $lines = @()
    foreach ($a in @($script:apps | Where-Object { $_.Kind -eq 'Win32' -and -not $_.Orphaned } | Select-Object -First 8)) {
        $c = Get-TWUninstallCommand -App $a -Quiet $true
        $lines += ('{0,-40} [{1}] quiet={2} -> {3} {4}' -f $a.Name.Substring(0, [Math]::Min(40, $a.Name.Length)), $a.InstallerType, $c.Quiet, (Split-Path -Leaf $c.Exe), $c.Args)
    }
    $lines | ForEach-Object { Write-Host "       $_" -ForegroundColor DarkGray }
    $true
}
Check 'Quet phan sot cho ung dung DANG CAI (chi doc, kiem tra khong gan co ung dung khac)' {
    $sample = @($script:apps | Where-Object { $_.Kind -eq 'Win32' -and $_.InstallLocation -and (Test-Path $_.InstallLocation) } | Select-Object -First 3)
    foreach ($a in $sample) {
        $others = @($script:apps | Where-Object { $_.RegistryPath -ne $a.RegistryPath })
        $sw = [Diagnostics.Stopwatch]::StartNew()
        $found = @(Find-TWLeftovers $a $others)
        Write-Host ("       {0}: {1} muc ({2:N1}s)" -f $a.Name, $found.Count, $sw.Elapsed.TotalSeconds) -ForegroundColor DarkGray
        foreach ($f in $found) { Write-Host ("         [{0,-10}] {1,-9} {2}  <- {3}" -f $f.Level, $f.Type, $f.Path, $f.Reason) -ForegroundColor DarkGray }
        foreach ($f in $found) {
            if ($f.Type -eq 'Thư mục' -and (Test-TWProtectedPath $f.Path)) { throw "goi y xoa thu muc duoc bao ve: $($f.Path)" }
            foreach ($o in $others) {
                $od = Get-TWAppInstallDir $o
                if ($f.Type -eq 'Thư mục' -and $od -and ((Test-TWUnder $od $f.Path) -or (Test-TWUnder $f.Path $od))) { throw "trung thu muc cua ung dung khac: $($f.Path) / $($o.Name)" }
            }
        }
    }
    $true
}
Check 'Quet phan sot cho ung dung GIA LAP da go (sandbox)' {
    $pub = 'LAWindowsTestPublisher'; $name = 'LAWindows Fake App'
    $appData = Join-Path $env:APPDATA $pub; $appDir = Join-Path $appData 'LAWindows Fake App'
    New-Item -ItemType Directory -Path $appDir -Force | Out-Null
    'cfg' | Set-Content "$appDir\settings.ini"
    New-Item -Path "HKCU:\Software\$pub\LAWindows Fake App" -Force | Out-Null
    try {
        $fake = [pscustomobject]@{ Kind = 'Win32'; Name = "$name 1.2.3 (x64)"; Publisher = "$pub Inc."; InstallLocation = ''; UninstallString = ''; DisplayIcon = ''; InnoPath = ''; RegistryPath = 'HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Uninstall\LAWindowsFakeNotExist' }
        $found = @(Find-TWLeftovers $fake $script:apps)
        $folder = $found | Where-Object { $_.Path -eq $appDir }
        $reg = $found | Where-Object { $_.Type -eq 'Registry' -and $_.Path -like "*\$pub\LAWindows Fake App" }
        if (-not $folder -or $folder.Level -ne 'Cao') { throw "khong tim thay thu muc phan sot muc Cao: $($found | Out-String)" }
        if (-not $reg) { throw 'khong tim thay khoa registry phan sot' }
        # Xoa thu: thu muc vao Thung rac, registry co sao luu
        foreach ($f in @($folder, $reg)) { if (-not (Remove-TWLeftover $f)) { throw "xoa that bai: $($f.Path)" } }
        if (Test-Path $appDir) { throw 'thu muc van con' }
        if (Test-Path "HKCU:\Software\$pub\LAWindows Fake App") { throw 'khoa registry van con' }
        $bak = @(Get-ChildItem (Join-Path $env:LAWINDOWS_DATADIR 'backups') -Filter '*.reg')
        if ($bak.Count -lt 1) { throw 'khong co file sao luu .reg' }
        "tim thay $($found.Count) muc, da xoa va sao luu ($($bak.Count) file .reg)"
    } finally {
        Remove-Item "HKCU:\Software\$pub" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item $appData -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# ---------- Startup (chi doc) ----------
Check 'Liet ke chuong trinh khoi dong' {
    $items = Get-TWStartupItems
    $items | ForEach-Object { Write-Host ("       {0,-30} {1,-5} {2}" -f $_.Name, $(if ($_.Enabled) { 'Bat' } else { 'Tat' }), $_.Source) -ForegroundColor DarkGray }
    "$($items.Count) muc"
}
Check 'Bat/tat khoi dong tren khoa gia lap' {
    $approved = 'HKCU:\Software\LAWindowsTest\StartupApproved'
    $item = [pscustomobject]@{ Name = 'Fake'; Approved = $approved; ValueName = 'Fake' }
    try {
        if (-not (Set-TWStartupEnabled $item $false)) { throw 'tat that bai' }
        if (Get-TWApprovedState $approved 'Fake') { throw 'van bat sau khi tat' }
        if (-not (Set-TWStartupEnabled $item $true)) { throw 'bat that bai' }
        if (-not (Get-TWApprovedState $approved 'Fake')) { throw 'van tat sau khi bat' }
        $true
    } finally { Remove-Item 'HKCU:\Software\LAWindowsTest' -Recurse -Force -ErrorAction SilentlyContinue }
}

# ---------- Tweaks ----------
Check 'Doc trang thai tat ca tinh chinh (chi doc)' {
    foreach ($t in (Get-TWTweakDefinitions)) { Write-Host ("       {0,-55} {1}" -f $t.name, (Get-TWTweakStatus $t)) -ForegroundColor DarkGray }
    $true
}
Check 'Ap dung + hoan tac tren khoa gia lap tra ve dung gia tri goc' {
    $base = 'HKCU:\Software\LAWindowsTest'
    New-Item -Path $base -Force | Out-Null
    Set-ItemProperty $base -Name Existing -Value 5 -Type DWord
    $tw = [pscustomobject]@{ id = 'test'; name = 'test tweak'; registry = @(
        [pscustomobject]@{ path = $base; name = 'Existing'; type = 'DWord'; value = 0; default = 1 },
        [pscustomobject]@{ path = "$base\New"; name = 'Fresh'; type = 'String'; value = 'x'; default = $null }) }
    try {
        if ((Get-TWTweakStatus $tw) -ne 'Chưa áp dụng') { throw 'trang thai ban dau sai' }
        if (-not (Invoke-TWTweakApply $tw)) { throw 'ap dung that bai' }
        if ((Get-TWTweakStatus $tw) -ne 'Đã áp dụng') { throw 'trang thai sau ap dung sai' }
        if (-not (Invoke-TWTweakApply $tw)) { throw 'ap dung lan 2 that bai' } # khong duoc ghi de gia tri goc
        if (-not (Invoke-TWTweakRevert $tw)) { throw 'hoan tac that bai' }
        $v = (Get-ItemProperty $base).Existing
        if ($v -ne 5) { throw "gia tri goc khong duoc khoi phuc: $v" }
        if ((Get-TWRegValue "$base\New" 'Fresh').Exists) { throw 'gia tri moi chua bi xoa khi hoan tac' }
        $true
    } finally { Remove-Item $base -Recurse -Force -ErrorAction SilentlyContinue }
}

# ---------- Disk ----------
Check 'Phan tich dung luong thu muc' {
    $r = Get-TWFolderBreakdown -Path $env:LOCALAPPDATA
    ($r | Select-Object -First 5 | ForEach-Object { "$($_.Name)=$(Format-TWSize $_.Bytes)" }) -join ', '
}

# ---------- File trung & file lon (sandbox) ----------
Check 'Tim file trung lap: dung noi dung, khong theo junction' {
    $box = Join-Path $sandbox 'dupes'; $outside = Join-Path $sandbox 'dupes_out'
    New-Item -ItemType Directory -Path "$box\sub", $outside -Force | Out-Null
    $rnd = New-Object byte[] (2MB); (New-Object Random 42).NextBytes($rnd)
    [IO.File]::WriteAllBytes("$box\a.bin", $rnd); [IO.File]::WriteAllBytes("$box\sub\a-copy.bin", $rnd)
    $rnd2 = $rnd.Clone(); $rnd2[2MB - 1] = $rnd2[2MB - 1] -bxor 0xFF
    [IO.File]::WriteAllBytes("$box\same-size-diff-end.bin", $rnd2)   # cung kich thuoc, cung 64KB dau, khac cuoi
    [IO.File]::WriteAllBytes("$outside\a-outside.bin", $rnd)
    cmd /c mklink /J "$box\link" "$outside" | Out-Null
    $g = @(Find-TWDuplicates -Roots @($box) -MinBytes 1MB)
    if ($g.Count -ne 1) { throw "mong doi 1 nhom, co $($g.Count)" }
    $names = @($g[0].Files | ForEach-Object { $_.Name })
    if ($names.Count -ne 2 -or $names -notcontains 'a.bin' -or $names -notcontains 'a-copy.bin') { throw "nhom sai: $($names -join ',')" }
    $large = @(Find-TWLargeFiles -Roots @($box) -MinBytes 1MB)
    if ($large.Count -ne 3) { throw "file lon: mong doi 3, co $($large.Count)" }
    'OK: 1 nhom trung (2 file), 3 file lon, khong di qua junction'
}
Check 'Bo qua thu muc he thong khi quet file trung' {
    $skip = Get-TWDefaultSkipPaths
    ($skip -contains $env:WINDIR.TrimEnd('\')) -and ($skip -contains $env:LOCALAPPDATA.TrimEnd('\'))
}

# ---------- Cai phan mem ----------
Check 'Danh muc phan mem hop le' {
    $c = Get-TWAppCatalog
    $dup = @($c | Group-Object id | Where-Object Count -gt 1)
    if ($dup) { throw "ID trung: $($dup.Name -join ',')" }
    foreach ($e in $c) { if (-not $e.id -or -not $e.name -or -not $e.match -or -not $e.category) { throw "thieu truong: $($e.id)" } }
    "$($c.Count) phan mem, $(@($c | Group-Object category).Count) nhom"
}
Check 'Nhan dien phan mem da cai (so voi danh sach ung dung)' {
    $c = Get-TWAppCatalog
    $inst = @($c | Where-Object { Test-TWCatalogInstalled $_ $script:apps })
    "da cai: " + (($inst | ForEach-Object { $_.name }) -join ', ')
}
Check 'Tim thay winget' { $w = Get-TWWingetPath; if (-not $w) { throw 'khong thay winget' }; $w }

# ---------- Cau hinh + dong lenh ----------
Check 'Xuat/nhap cau hinh giu nguyen noi dung' {
    $f = Join-Path $sandbox 'profile.json'
    $p = New-TWProfile -Name 'Thử' -Clean @('win.usertemp', 'br.chrome') -Tweaks @('ux.fileext') -UninstallStore @('Microsoft.BingNews') -UninstallWin32 @('Fake App*') -Install @('7zip.7zip')
    Save-TWProfile $p $f
    $r = Read-TWProfile $f
    if ($r.name -ne 'Thử' -or ($r.clean -join ',') -ne 'win.usertemp,br.chrome' -or ($r.tweaks -join ',') -ne 'ux.fileext' -or
        ($r.uninstallStore -join ',') -ne 'Microsoft.BingNews' -or ($r.uninstallWin32 -join ',') -ne 'Fake App*' -or ($r.install -join ',') -ne '7zip.7zip') { throw ($r | ConvertTo-Json) }
    $p2 = New-TWProfile -Clean @('khong.ton.tai'); $w = Test-TWProfile $p2
    if ($w.Count -ne 1) { throw 'khong canh bao ID la' }
    $true
}
Check 'Dong lenh: chay thu khong thay doi gi, ma thoat 0' {
    $f = Join-Path $sandbox 'cli.json'
    Save-TWProfile (New-TWProfile -Clean @('win.usertemp', 'win.thumbcache') -Tweaks @('ux.fileext', 'ux.thispc') -UninstallStore @('Khong.Ton.Tai') -Install @('7zip.7zip', 'VideoLAN.VLC')) $f
    $before = (Get-TWTweakStatus (Get-TWTweakDefinitions | Where-Object id -eq 'ux.thispc'))
    $out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$root\LAWindows-Cli.ps1" -Config $f -All 2>&1
    $code = $LASTEXITCODE
    $after = (Get-TWTweakStatus (Get-TWTweakDefinitions | Where-Object id -eq 'ux.thispc'))
    $out | Select-Object -Last 14 | ForEach-Object { Write-Host "       $_" -ForegroundColor DarkGray }
    if ($code -ne 0) { throw "ma thoat $code" }
    if ($before -ne $after) { throw 'chay thu da thay doi tinh chinh!' }
    $true
}
Check 'Dong lenh: -Yes khi khong co quyen admin bi tu choi (ma 2)' {
    if (Test-TWAdmin) { return 'bo qua (dang chay admin)' }
    $f = Join-Path $sandbox 'cli.json'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$root\LAWindows-Cli.ps1" -Config $f -Clean -Yes *> $null
    $LASTEXITCODE -eq 2
}
Check 'Tao trigger lich (khong dang ky tac vu)' {
    $at = Get-Date '20:30'
    $t1 = New-TWScheduleTrigger -Frequency Weekly -Day Friday -At $at
    $t2 = New-TWScheduleTrigger -Frequency Monthly -Day Sunday -At $at
    $t3 = New-TWScheduleTrigger -Frequency Daily -At $at
    ($t1.WeeksInterval -eq 1) -and ($t2.WeeksInterval -eq 4) -and ($t3.DaysInterval -eq 1)
}


# ---------- Phan loi C# ----------
Check 'Loi C#: xoa chi trong thu muc goc, bo qua file ngoai, xoa thu muc rong, duong dan dai' {
    $box = Join-Path $sandbox 'core'; $outside = Join-Path $sandbox 'outside.txt'
    $deep = Join-Path $box ('a' * 120); $deep = Join-Path $deep ('b' * 120); $deep = Join-Path $deep 'c'
    [void][IO.Directory]::CreateDirectory('\\?\' + $deep)
    [IO.File]::WriteAllText('\\?\' + (Join-Path $deep 'long.tmp'), 'x' * 100)
    [IO.File]::WriteAllText((Join-Path $box 'ro.tmp'), 'y'); (Get-Item (Join-Path $box 'ro.tmp')).IsReadOnly = $true
    [IO.File]::WriteAllText($outside, 'z')
    $scan = New-Object LAWindows.CleanScanJob; $scan.AddTarget($box, '*', $true, 0); [void]$scan.Start(); [void]$scan.Wait(30000)
    if ($scan.Files.Count -ne 2) { throw "quet thay $($scan.Files.Count) file" }
    $del = New-Object LAWindows.DeleteJob; $del.Files = $scan.Files; $del.Files.Add($outside); $del.AddRoot($box, $true)
    [void]$del.Start(); [void]$del.Wait(30000)
    if ($del.Deleted -ne 2 -or $del.OutsideRoots -ne 1) { throw "xoa $($del.Deleted), ngoai goc $($del.OutsideRoots)" }
    if (-not (Test-Path $outside)) { throw 'da xoa file ngoai thu muc goc!' }
    if (@(Get-ChildItem $box -Force).Count -ne 0) { throw 'con thu muc rong' }
    "che do loi: $script:TWCoreMode"
}

# ---------- Tinh nang moi ----------
Check 'Doc bang winget upgrade' {
    $lines = @('   - ', 'Name                     Id                  Version   Available Source', '-----------------------------------------------------------------------',
        '7-Zip 26.01 (x64)        7zip.7zip           26.01     26.06     winget', 'Trình gõ tiếng Việt      lamquangminh.EVKey  5.0       5.1       winget',
        '2 upgrades available.')
    $t = @(ConvertFrom-TWWingetTable $lines | ForEach-Object { $_ })
    if ($t.Count -ne 2 -or $t[0].Id -ne '7zip.7zip' -or $t[0].Available -ne '26.06' -or $t[1].Name -ne 'Trình gõ tiếng Việt') { throw ($t | Out-String) }
    $true
}
Check 'Driver cu: giu ban moi nhat va ban dang dung' {
    $mk = { param($n, $v, $p) [pscustomobject]@{ Driver = $n; OriginalFileName = "C:\W\FileRepository\$p\x.inf"; ProviderName = 'Hang'; ClassName = 'Display'; Version = $v; Date = (Get-Date) } }
    $d = @((& $mk 'oem1.inf' '1.0.1' 'a'), (& $mk 'oem2.inf' '1.0.5' 'b'), (& $mk 'oem3.inf' '1.0.3' 'c'), (& $mk 'oem4.inf' '1.0.2' 'd'), (& $mk 'mykb.inf' '0.1' 'e'))
    $r = @(Select-TWOldDrivers -Drivers $d -InUse @('oem3.inf'))
    $old = @($r | Where-Object Old | ForEach-Object Driver | Sort-Object)
    if (($old -join ',') -ne 'oem1.inf,oem4.inf') { throw "ban cu: $($old -join ',')" }
    if (@($r | Where-Object Driver -eq 'mykb.inf').Count) { throw 'xet ca driver khong phai oemNN.inf' }
    $true
}
Check 'Loi tat hong: chi bao khi o cung co dinh va file khong con' {
    (Test-TWLocalPathMissing "$env:SystemDrive\khong\ton\tai.exe") -and -not (Test-TWLocalPathMissing "$env:WINDIR\notepad.exe") -and
    -not (Test-TWLocalPathMissing '\\may-khac\share\a.exe') -and -not (Test-TWLocalPathMissing 'https://example.com') -and -not (Test-TWLocalPathMissing '')
}
Check 'Tim loi tat & muc hong (chi doc)' { $b = @(Find-TWBrokenItems -InstalledApps $script:apps); "$($b.Count) muc: " + (($b | ForEach-Object { $_.Type } | Group-Object | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ', ') }
Check 'Bao cao thong tin may (chi doc)' {
    $r = @(Get-TWSystemReport -StartupCount 3)
    if (-not ($r | Where-Object Group -eq 'CPU') -or -not ($r | Where-Object Name -eq 'RAM')) { throw 'thieu CPU/RAM' }
    $f = Join-Path $sandbox 'report.txt'; Export-TWSystemReport $r $f
    "$($r.Count) muc, file $((Get-Item $f).Length) byte"
}
Check 'Cap nhat: so phien ban, doc SHA256SUMS' {
    $sums = "$('a' * 64)  LAWindows.exe`n$('B' * 64)  LAWindows.zip"
    ((ConvertTo-TWVersionObj 'v2.1.0') -gt (ConvertTo-TWVersionObj '2.0.9')) -and ((ConvertTo-TWVersionObj '2.0.0') -eq (ConvertTo-TWVersionObj 'v2.0.0')) -and
    ((Get-TWExpectedHash $sums 'LAWindows.zip') -eq ('B' * 64)) -and ($null -eq (Get-TWExpectedHash $sums 'khac.zip'))
}
Check 'Cap nhat: chep file thay lib/data, giu file nguoi dung' {
    $from = Join-Path $sandbox 'upd-from'; $to = Join-Path $sandbox 'upd-to'
    foreach ($d in "$from\lib", "$from\data", "$to\lib", "$to\data") { New-Item -ItemType Directory -Path $d -Force | Out-Null }
    'moi' | Set-Content "$from\lib\A.ps1"; 'moi' | Set-Content "$from\LAWindows.ps1"; '2.0.1' | Set-Content "$from\version.txt"
    'cu' | Set-Content "$to\lib\Old.ps1"; 'cua toi' | Set-Content "$to\schedule-profile.json"
    Copy-TWAppFiles -From $from -To $to
    (Test-Path "$to\lib\A.ps1") -and -not (Test-Path "$to\lib\Old.ps1") -and (Test-Path "$to\schedule-profile.json") -and ((Get-Content "$to\version.txt") -eq '2.0.1')
}
Check 'Cap nhat: file phu dang bi khoa khong lam hong cap nhat, version.txt chep sau cung' {
    $from = Join-Path $sandbox 'upd-from'; $to = Join-Path $sandbox 'upd-to'
    New-Item -ItemType Directory -Force "$from\lib", "$to\lib" | Out-Null
    'moi' | Set-Content "$from\lib\A.ps1"; 'moi' | Set-Content "$from\LAWindows.ps1"; '9.9.9' | Set-Content "$from\version.txt"; 'moi' | Set-Content "$from\Anh.ico"
    'cu' | Set-Content "$to\Anh.ico"; '1.0.0' | Set-Content "$to\version.txt"
    $lock = [IO.File]::Open("$to\Anh.ico", 'Open', 'Read', 'Read')   # gia lap cua so dang giu file bieu tuong
    try { Copy-TWAppFiles -From $from -To $to } finally { $lock.Close() }
    ((Get-Content "$to\version.txt") -eq '9.9.9') -and ((Get-Content "$to\LAWindows.ps1") -eq 'moi') -and ((Get-Content "$to\Anh.ico") -eq 'cu')
}
Check 'Cap nhat: doc ket qua GitHub (du lieu mau)' {
    $json = '{"tag_name":"v9.9.9","body":"Ghi chú","html_url":"https://github.com/x/y/releases/tag/v9.9.9","assets":[{"name":"LAWindows.zip","browser_download_url":"https://e/z"},{"name":"SHA256SUMS.txt","browser_download_url":"https://e/s"}]}'
    $i = ConvertFrom-TWReleaseJson $json
    $i.Newer -and $i.Latest -eq '9.9.9' -and $i.ZipUrl -eq 'https://e/z' -and $i.SumsUrl -eq 'https://e/s' -and -not $i.ExeUrl
}

Check 'Doi ten: xoa loi tat va thu muc cai TidyWin cu (gia lap)' {
    function Test-TWAdmin { $true }
    $ld = Join-Path $sandbox 'Program Files\TidyWin'; New-Item -ItemType Directory "$ld\lib" -Force | Out-Null; 'x' | Set-Content "$ld\TidyWin.ps1"
    $lnk = Join-Path $sandbox 'TidyWin.lnk'; 'x' | Set-Content $lnk
    Invoke-TWLegacyCleanup -LegacyDir $ld -LegacyLink $lnk -LegacyTaskPath '\LAWindowsTestKhongCo\'
    -not (Test-Path $ld) -and -not (Test-Path $lnk)
}
Check 'Doi ten: chep du lieu TidyWin cu sang LAWindows' {
    $la = Join-Path $sandbox 'la'; New-Item -ItemType Directory "$la\TidyWin\backups" -Force | Out-Null
    'reg' | Set-Content "$la\TidyWin\backups\a.reg"; '{"autoCheckUpdate":false}' | Set-Content "$la\TidyWin\settings.json"
    $cmd = "`$env:LAWINDOWS_DATADIR=`$null; `$env:LOCALAPPDATA='$la'; . '$root\lib\Common.ps1'; Initialize-TWEnvironment; `$script:TWMigratedData"
    $r = & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $cmd
    ($r -eq 'True') -and (Test-Path "$la\LAWindows\backups\a.reg") -and (Test-Path "$la\LAWindows\settings.json") -and (Test-Path "$la\TidyWin")
}

# ---------- Ban 2.3: tong quan, tien trinh, dich vu, sua loi nhanh, du an cu, phien ban cu ----------
Check 'Loi C#: khong xoa qua junction doi cho sau khi quet' {
    $box = Join-Path $sandbox 'jbox'; $out = Join-Path $sandbox 'jout'
    New-Item -ItemType Directory -Force "$box\x", $out | Out-Null
    'a' | Set-Content "$box\x\victim.txt"; 'giu' | Set-Content "$out\victim.txt"; (Get-Item "$out\victim.txt").LastWriteTime = (Get-Date).AddDays(-3)
    $files = New-Object 'System.Collections.Generic.List[string]'; $files.Add("$box\x\victim.txt")
    Remove-Item "$box\x" -Recurse -Force
    cmd /c mklink /J "$box\x" "$out" | Out-Null
    try {
        $del = New-Object LAWindows.DeleteJob; $del.Files = $files; $del.AddRoot($box, $true, 24)
        [void]$del.Start(); [void]$del.Wait(20000)
        (Test-Path "$out\victim.txt") -and $del.Deleted -eq 0 -and $del.OutsideRoots -eq 1
    } finally { cmd /c rmdir "$box\x" | Out-Null }
}
Check 'Loi C#: thu muc rong moi tao duoc giu, thu muc cu da don duoc xoa' {
    $box = Join-Path $sandbox 'agebox'
    New-Item -ItemType Directory -Force "$box\new", "$box\olddata" | Out-Null
    'x' | Set-Content "$box\olddata\f.tmp"; (Get-Item "$box\olddata\f.tmp").LastWriteTime = (Get-Date).AddDays(-3)
    (Get-Item "$box\olddata").LastWriteTime = (Get-Date).AddDays(-3)
    $files = New-Object 'System.Collections.Generic.List[string]'; $files.Add("$box\olddata\f.tmp")
    $del = New-Object LAWindows.DeleteJob; $del.Files = $files; $del.AddRoot($box, $true, 24)
    [void]$del.Start(); [void]$del.Wait(20000)
    (Test-Path "$box\new") -and -not (Test-Path "$box\olddata")
}
Check 'Phien ban cu: giu ban moi nhat va ban dang chay' {
    $p = Join-Path $sandbox 'apps'
    foreach ($v in 'app-1.0.9', 'app-1.0.10', 'app-1.0.2', 'app-0.9.1', 'packages') { New-Item -ItemType Directory -Force "$p\$v" | Out-Null }
    $old = @(Get-TWOldVersionDirs $p 'app-' @("$p\app-0.9.1\x.exe") | ForEach-Object { Split-Path $_ -Leaf } | Sort-Object)
    ($old -join ',') -eq 'app-1.0.2,app-1.0.9'
}
Check 'Phien ban cu: muc don co trong cleaners.json va quet duoc' {
    $c = Get-TWCleanerDefinitions | Where-Object { $_.id -eq 'app.oldversions' }
    $r = Invoke-TWCleanerScan $c
    $c.special -eq 'OldVersions' -and $c.default -and $r.Count -ge 0
}
Check 'Du an cu: nhan dung thu muc build, bo qua node_modules mo coi va thu muc an' {
    $b = Join-Path $sandbox 'proj'
    New-Item -ItemType Directory -Force "$b\web\node_modules\x", "$b\rs\target", "$b\py\.venv", "$b\loose\node_modules", "$b\.cache\tool\node_modules", "$b\web\src" | Out-Null
    '{}' | Set-Content "$b\web\package.json"; 'x' | Set-Content "$b\rs\Cargo.toml"; 'home=x' | Set-Content "$b\py\.venv\pyvenv.cfg"
    '{}' | Set-Content "$b\.cache\tool\package.json"; 'x' * 5000 | Set-Content "$b\web\node_modules\x\big.js"
    foreach ($f in Get-ChildItem "$b\web" -Recurse -File) { $f.LastWriteTime = (Get-Date).AddDays(-90) }
    $hits = @(Find-TWProjectArtifacts -Root $b)
    $names = ($hits | ForEach-Object { $_.FullName.Substring($b.Length) } | Sort-Object) -join ','
    $web = $hits | Where-Object { $_.Kind -eq 'Node.js' }
    ($names -eq '\py\.venv,\rs\target,\web\node_modules') -and $web.Stale -and $web.Bytes -gt 4000 -and -not ($hits | Where-Object { $_.Kind -eq 'Rust' }).Stale
}
Check 'Tong quan: cham diem tu du lieu mau' {
    $good = Get-TWHealthScore @{ JunkBytes = 50MB; SysFree = 200GB; SysTotal = 500GB; StartupCount = 3; RamTotal = 16GB; RamLoad = 40; SystemHdd = $false; UptimeDays = 1; Schedule = $true; Admin = $true }
    $bad = Get-TWHealthScore @{ JunkBytes = 3GB; SysFree = 5GB; SysTotal = 120GB; StartupCount = 14; RamTotal = 3GB; RamLoad = 95; SystemHdd = $true; UptimeDays = 20; Schedule = $null; Admin = $false }
    $good.Score -ge 85 -and $good.Level -eq 'Tốt' -and $bad.Score -lt 65 -and $bad.Level -eq 'Cần tối ưu' -and
        @($bad.Items | Where-Object { $_.Tab -eq 'TabSvc' }).Count -ge 1
}
Check 'Tien trinh: bo nho, gom nhom, bao ve tien trinh he thong, bo phien khac' {
    $m = Get-TWMemoryStatus
    $snap = @(
        [pscustomobject]@{ Id = 11; Name = 'chrome'; Description = 'Google Chrome'; Path = 'C:\c.exe'; WorkingSet = 300MB; Cpu = 2.0; Hung = $false; SessionId = 1 }
        [pscustomobject]@{ Id = 12; Name = 'chrome'; Description = ''; Path = ''; WorkingSet = 200MB; Cpu = 1.0; Hung = $true; SessionId = 1 }
        [pscustomobject]@{ Id = 13; Name = 'svchost'; Description = ''; Path = ''; WorkingSet = 900MB; Cpu = 0; Hung = $false; SessionId = 0 }
        [pscustomobject]@{ Id = 14; Name = 'chrome'; Description = ''; Path = ''; WorkingSet = 999MB; Cpu = 0; Hung = $false; SessionId = 2 }
    )
    $g = @(ConvertTo-TWProcessGroups $snap 1)
    $ch = $g | Where-Object { $_.Name -eq 'chrome' }
    $m.Total -gt 0 -and $m.Load -ge 0 -and $g.Count -eq 2 -and $g[0].Name -eq 'svchost' -and $g[0].Protected -and
        $ch.Count -eq 2 -and $ch.Memory -eq 500MB -and $ch.Hung -and -not $ch.Protected -and (@($ch.Ids) -notcontains 14)
}
Check 'Tien trinh: chup nhanh that (chi doc)' {
    $g = @(Get-TWProcessGroups 200)
    $g.Count -gt 5 -and ($g | Where-Object { $_.Name -eq 'powershell' })
}
Check 'Dich vu: doc danh sach, che do khoi dong, ngay gio Windows Update' {
    $list = @(Get-TWServiceList -SystemIsHdd $null)
    $sys = $list | Where-Object { $_.Name -eq 'SysMain' }
    ($list.Count -ge 10) -and ((ConvertTo-TWStartMode 4) -eq 'disabled') -and ((ConvertTo-TWStartMode 2) -eq 'auto') -and
        -not $sys.Recommended -and ((ConvertFrom-TWUtcText '2026-12-31T10:00:00Z').ToUniversalTime().Hour -eq 10)
}
Check 'Che do nguon: doc ket qua powercfg (du lieu mau)' {
    $lines = @('Existing Power Schemes (* Active)', '-----------------------------------',
        'Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced)',
        'Power Scheme GUID: 8C5E7FDA-E8BF-4A96-9A85-A6E23A8C635C  (High performance) *')
    $p = @(ConvertFrom-TWPowerCfgList $lines)
    $p.Count -eq 2 -and $p[1].Active -and $p[1].Guid -eq '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' -and $p[0].Name -eq 'Balanced'
}
Check 'Sua loi nhanh: du 9 the, moi the co script' {
    $f = @(Get-TWQuickFixes)
    $f.Count -eq 9 -and -not ($f | Where-Object { -not $_.Script -or -not $_.Name -or -not $_.Desc }) -and ($f | Where-Object { $_.Id -eq 'prtsc' })
}
Check 'Registry nhieu dong: gop vao danh sach co san, kiem tra theo tung muc' {
    $k = 'HKCU:\Software\LAWindowsTest\Multi'
    try {
        Set-TWRegValue $k 'L' @('cong-ty') 'MultiString'
        $t = [pscustomobject]@{ id = 't.multi'; registry = @([pscustomobject]@{ path = $k; name = 'L'; type = 'MultiString'; value = @('Microsoft.ScreenSketch_8wekyb3d8bbwe') }) }
        $before = Get-TWTweakStatus $t
        [void](Invoke-TWTweakApply $t)
        $after = @((Get-ItemProperty $k).L); $st = Get-TWTweakStatus $t
        [void](Invoke-TWTweakRevert $t)
        $rev = @((Get-ItemProperty $k).L)
        $before -eq 'Chưa áp dụng' -and ($after -join '|') -eq 'cong-ty|Microsoft.ScreenSketch_8wekyb3d8bbwe' -and $st -eq 'Đã áp dụng' -and ($rev -join '|') -eq 'cong-ty'
    } finally { Remove-Item 'HKCU:\Software\LAWindowsTest' -Recurse -Force -ErrorAction SilentlyContinue }
}
Check 'Tinh chinh chay nen: Snipping Tool duoc ngoai le' {
    $t = (Get-TWTweakDefinitions | Where-Object { $_.id -eq 'perf.bgapps' })
    $e = $t.registry | Where-Object { $_.name -eq 'LetAppsRunInBackground_ForceAllowTheseApps' }
    $e.type -eq 'MultiString' -and (@($e.value) -contains 'Microsoft.ScreenSketch_8wekyb3d8bbwe')
}
Check 'Tim kiem: ky tu dac biet khong gay loi' {
    $q = [Management.Automation.WildcardPattern]::Escape('C++ [x64]')
    'Microsoft Visual C++ [x64] Runtime' -like "*$q*"
}

Check 'May in: du lieu sua loi va bang ma loi hop le' {
    $d = Get-TWPrintFixData
    $ids = @($d.Fixes | ForEach-Object { $_.id })
    $allIds = @((Import-TWJson 'data\printfix.json').fixes | ForEach-Object { $_.id })
    $badRef = @($d.Errors | ForEach-Object { $_.fixes } | Where-Object { $allIds -notcontains $_ })
    $badFix = @($d.Fixes | Where-Object { -not $_.name -or -not $_.desc -or $_.role -notin 'host', 'client', 'both' -or (-not $_.handler -and -not $_.registry -and -not $_.services) })
    $ids.Count -ge 8 -and $d.Errors.Count -ge 10 -and -not $badRef -and -not $badFix -and ($d.Fixes | Where-Object { $_.id -eq 'pf.rpcprivacy' }).risk
}
Check 'May in: chuan hoa ma loi va tim cach sua' {
    $d = Get-TWPrintFixData
    (ConvertTo-TWErrorCode '11b') -eq '0x0000011b' -and (ConvertTo-TWErrorCode '0x80070709') -eq '0x00000709' -and
    (ConvertTo-TWErrorCode '80070035') -eq '0x80070035' -and (ConvertTo-TWErrorCode '3227320323') -eq '3227320323' -and
    $null -eq (ConvertTo-TWErrorCode 'abc xyz') -and (Find-TWPrintError '0x0000011B' $d).code -eq '0x0000011b' -and
    $null -eq (Find-TWPrintError '0x12345678' $d)
}
Check 'May in: sua va hoan tac registry, danh gia trang thai' {
    $k = 'HKCU:\Software\LAWindowsTest\Print'
    try {
        Set-TWRegValue $k 'Mode' 5 'DWord'
        $f = [pscustomobject]@{ id = 'pf.test'; role = 'client'; admin = $false; name = 'test'; registry = @([pscustomobject]@{ path = $k; name = 'Mode'; type = 'DWord'; value = 1; default = $null }, [pscustomobject]@{ path = $k; name = 'New'; type = 'DWord'; value = 0; default = $null }) }
        $s0 = Get-TWPrintFixStatus $f
        [void](Invoke-TWPrintFix $f)
        $s1 = Get-TWPrintFixStatus $f
        [void](Undo-TWPrintFix $f)
        $p = Get-ItemProperty $k
        -not $s0.Ok -and -not $s0.ByUs -and $s1.Ok -and $s1.ByUs -and $p.Mode -eq 5 -and $null -eq $p.New -and -not (Get-TWPrintFixStatus $f).ByUs
    } finally { Remove-Item 'HKCU:\Software\LAWindowsTest' -Recurse -Force -ErrorAction SilentlyContinue }
}
Check 'May in: kiem tra may chu khong ton tai tra loi ro rang' {
    $r = Test-TWPrintServer 'lawindows-khong-co-may-nay-xyz'
    -not $r.Address -and -not $r.Smb -and $r.Error -match 'Không tìm thấy'
}

# ---------- Toi uu tu dong, Dashboard, mang, may in (chi doc) ----------
Check 'Goi toi uu: moi buoc tro toi tinh chinh / muc don rac co that' {
    $tw = @(Get-TWTweakDefinitions | ForEach-Object { $_.id }); $cl = @(Get-TWCleanerDefinitions | ForEach-Object { $_.id })
    $types = 'tweaks', 'clean', 'bloat', 'services', 'power', 'dns', 'trim', 'firewall', 'defender'
    $bad = @()
    $ps = @(Get-TWPresets)
    if ($ps.Count -lt 5) { throw "chi co $($ps.Count) goi" }
    foreach ($p in $ps) {
        if (-not $p.id -or -not $p.name -or -not $p.icon -or -not @($p.steps).Count) { $bad += "$($p.id): thieu truong" }
        [void][Convert]::ToInt32([string]$p.icon, 16)
        foreach ($st in @($p.steps)) {
            if ($types -notcontains $st.type) { $bad += "$($p.id): loai '$($st.type)'" }
            if ($st.type -eq 'tweaks') { foreach ($i in @($st.ids)) { if ($tw -notcontains $i) { $bad += "$($p.id): tinh chinh '$i'" } } }
            if ($st.type -eq 'clean' -and $st.ids) { foreach ($i in @($st.ids)) { if ($cl -notcontains $i) { $bad += "$($p.id): don rac '$i'" } } }
        }
    }
    if ($bad) { throw ($bad -join '; ') }
    "$($ps.Count) goi"
}
Check 'Tinh chinh bao mat: doc trang thai' {
    $sec = @(Get-TWTweakDefinitions | Where-Object { $_.group -eq 'Bảo mật' })
    if ($sec.Count -lt 5) { throw "chi co $($sec.Count)" }
    (@($sec | ForEach-Object { Get-TWTweakStatus $_ }) -join ', ')
}
Check 'Dashboard: doc cau hinh may (chi doc)' {
    $d = & $script:TWDashCollector
    if (-not $d.CpuName -or $d.RamTotal -le 0 -or -not $d.OsName) { throw 'thieu CPU / RAM / he dieu hanh' }
    "$($d.Maker) $($d.Model) · $($d.CpuName) · $(@($d.Disks).Count) o dia · $(@($d.Nets).Count) card mang"
}
Check 'Dashboard: % CPU va GPU' {
    [void](Get-TWCpuLoad); Start-Sleep -Milliseconds 300; $c = Get-TWCpuLoad
    $g = & $script:TWGpuCollector
    if ($c -lt 0 -or $c -gt 100) { throw "CPU $c" }
    ('CPU {0:N0}% · GPU {1}' -f $c, $(if ($g.Util -ge 0) { '{0:N0}%' -f $g.Util } else { 'khong doc duoc' }))
}
Check 'Trang tai driver theo hang' {
    ((Get-TWDriverSupportUrl 'Dell Inc.' 'OptiPlex 3000' 'ABC1234') -like 'https://www.dell.com/support/*ABC1234*') -and
    ((Get-TWDriverSupportUrl 'LENOVO' 'ThinkPad (20XX)' 'PF12345') -like 'https://pcsupport.lenovo.com/*PF12345') -and
    ((Get-TWDriverSupportUrl 'HP' 'EliteBook 840' 'Default string') -like 'https://www.google.com/search?q=*support.hp.com*') -and
    ((Get-TWDriverSupportUrl 'To Be Filled By O.E.M.' 'B660M' '') -like 'https://www.google.com/search?q=*')
}
Check 'Mang: bo DNS, tom tat card mang' {
    $keys = @($script:TWDnsPresets.Keys)
    if ($keys -notcontains 'auto' -or $keys -notcontains 'google') { throw 'thieu bo DNS' }
    $t = Get-TWNetSummary; if (-not $t) { throw 'rong' }
    ($t -split "`n")[0]
}
Check 'May in: liet ke may in that (bo may in ao)' { $p = @(Get-TWPhysicalPrinters); "$($p.Count) may in" + $(if (@($p | Where-Object { $_.Name -match 'PDF|XPS|OneNote' })) { throw 'con may in ao' }) }
Check 'May in: Local Port sai dinh dang bi tu choi' {
    $bad = 0
    foreach ($x in 'abc', '\\may', '\\may\', 'may\in') { try { [void](Add-TWLocalPrinterPort $x) } catch { $bad++ } }
    $bad -eq 4
}

Check 'Ban quyen: doc Windows / Office, nhan dang key' {
    $p = @(Get-TWSppProducts); if (-not @($p | Where-Object Kind -eq 'Windows')) { throw 'khong thay Windows' }
    if (-not (Test-TWProductKey 'abcde-12345-FGHIJ-67890-KLMNO') -or (Test-TWProductKey 'ABCDE-12345')) { throw 'kiem tra key sai' }
    if ((Get-TWLicenseStatusText 1 0)[0] -ne 'Đã kích hoạt vĩnh viễn' -or (Get-TWLicenseStatusText 5 0)[1] -ne 'Cần sửa') { throw 'trang thai sai' }
    $r = Get-TWLicenseReasonText 3221549065; if ($r[0] -ne 'C004F009' -or $r[1] -notmatch 'dùng thử') { throw 'ma ly do sai' }
    if ((Get-TWLicenseReasonText 0)[0] -ne '00000000') { throw 'ma 0 sai' }
    "$($p.Count) san pham: " + (($p | ForEach-Object { "$($_.Kind)=$($_.Level)" }) -join ', ')
}
Check 'Thiet lap: ten may, tai khoan, nguon' {
    if (-not (Test-TWComputerName 'KETOAN-01') -or (Test-TWComputerName '12345') -or (Test-TWComputerName 'may_tinh') -or (Test-TWComputerName 'ABCDEFGHIJKLMNOP')) { throw 'ten may sai' }
    if (-not (Test-TWUserName 'Ke toan') -or (Test-TWUserName 'a/b')) { throw 'ten tai khoan sai' }
    $q = ConvertFrom-TWPowerQuery @('  Current AC Power Setting Index: 0x00000258', '  Current DC Power Setting Index: 0x0000012c')
    if ($q.AC -ne 600 -or $q.DC -ne 300) { throw 'doc powercfg sai' }
    $a = @(Get-TWLocalAccounts); if (-not @($a | Where-Object IsMe)) { throw 'khong thay tai khoan hien tai' }
    "$($a.Count) tai khoan; ngu dong: $((Get-TWPowerOptions).Hibernate)"
}

Check 'winget: nhan ra App Installer qua cu / thieu' {
    $real = Get-TWWingetPath -Refresh
    function Get-TWAppInstallerPackage { [pscustomobject]@{ Version = '1.11.13404.0'; InstallLocation = 'C:\x' } }
    if (Get-TWWingetPath -Refresh) { throw 'ban cu van duoc coi la dung duoc' }
    function Get-TWAppInstallerPackage { $null }
    if (Get-TWWingetPath -Refresh) { throw 'thieu goi van duoc coi la co winget' }
    if (-not (Get-TWWingetProblem)) { throw 'khong bao ly do' }
    Remove-Item Function:\Get-TWAppInstallerPackage; [void](Get-TWWingetPath -Refresh)
    "may nay: $real"
}

Check 'Cai truc tiep: doc manifest winget, chon bo cai' {
    $y = @"
PackageIdentifier: A.B
PackageVersion: "1.2"
InstallerType: nullsoft
MinimumOSVersion: 10.0.0.0
InstallerSwitches:
  Silent: /S /x
Installers:
- Architecture: x86
  InstallerUrl: https://a/x86.exe
  InstallerSha256: aa
- Architecture: x64
  InstallerUrl: https://a/x64.exe
  InstallerSha256: bb
  InstallerSuccessCodes:
  - 1
- Architecture: x64
  InstallerType: msi
  InstallerUrl: https://a/new.msi
  InstallerSha256: cc
  MinimumOSVersion: 10.0.99999.0
"@
    $m = ConvertFrom-TWSimpleYaml $y
    if ($m.PackageVersion -ne '1.2' -or @($m.Installers).Count -ne 3 -or $m.InstallerSwitches.Silent -ne '/S /x') { throw 'doc YAML sai' }
    $sel = Select-TWInstaller $m ([version]'10.0.14393.0')
    if ([Environment]::Is64BitOperatingSystem -and ($sel.Url -ne 'https://a/x64.exe' -or $sel.Sha256 -ne 'BB' -or $sel.SuccessCodes -notcontains 1)) { throw "chon sai: $($sel.Url)" }
    if ((Get-TWSilentArgs 'msi' @{} 'C:\a.msi').Exe -notmatch 'msiexec') { throw 'msi sai' }
    if ((Get-TWSilentArgs 'inno' @{} 'C:\a.exe').Args -notmatch 'VERYSILENT') { throw 'inno sai' }
    $v = @('9.0', '10.1', '10.0.2', '1.15') | Sort-Object { Compare-TWVersionKey $_ } -Descending
    if ($v[0] -ne '10.1' -or $v[-1] -ne '1.15') { throw "sap xep phien ban sai: $v" }
    if ((Get-TWManifestPath 'Notepad++.Notepad++') -ne 'manifests/n/Notepad%2B%2B/Notepad%2B%2B') { throw 'duong dan manifest sai' }
    'ok'
}
Check 'Thanh phan Windows: kiem tra thieu / du' {
    $p = @(Get-TWPrereqStatus)
    if ($p.Count -lt 8 -or @($p | Where-Object { -not $_.State }).Count) { throw 'thieu trang thai' }
    $m = @(Get-TWMissingEssentials)
    "$($p.Count) thanh phan, thieu: " + (@($p | Where-Object State -eq 'Thiếu' | ForEach-Object Key) -join ',') + " | can thiet thieu: $($m.Count)"
}

Check 'Thong ke an danh: noi dung gui, ma may, POST' {
    $j = Get-TWStatsPayload | ConvertFrom-Json
    if ($j.id -notmatch '^[0-9a-f]{32}$' -or $j.v -ne (Get-TWVersion) -or -not $j.build) { throw 'thieu truong' }
    if ((Get-TWInstallId) -ne $j.id) { throw 'ma may doi giua hai lan' }
    $raw = Get-TWStatsPayload
    foreach ($bad in $env:COMPUTERNAME, $env:USERNAME) { if ($bad -and $raw -match [regex]::Escape($bad)) { throw "lo thong tin: $bad" } }
    function Get-TWUpdateConfig { [pscustomobject]@{ repo = 'x/y'; statsUrl = '' } }
    if (Start-TWStatsPing) { throw 'khong co URL ma van gui' }
    # Gui that toi may chu thu tren may nay
    $port = Get-Random -Minimum 20000 -Maximum 60000
    $l = New-Object Net.HttpListener; $l.Prefixes.Add("http://localhost:$port/"); $l.Start()
    try {
        $job = New-Object LAWindows.HttpJob; $job.Url = "http://localhost:$port/"; $job.Body = $raw; $job.Accept = '*/*'; [void]$job.Start()
        $ctx = $l.GetContextAsync(); if (-not $ctx.Wait(10000)) { throw 'khong nhan duoc' }
        $c = $ctx.Result; $body = (New-Object IO.StreamReader $c.Request.InputStream).ReadToEnd()
        $b = [Text.Encoding]::UTF8.GetBytes('ok'); $c.Response.OutputStream.Write($b, 0, 2); $c.Response.Close()
        [void]$job.Wait(10000)
        if ($c.Request.HttpMethod -ne 'POST' -or $body -ne $raw -or $job.Text -ne 'ok' -or $job.Error) { throw "POST sai: $($c.Request.HttpMethod) $($job.Error)" }
        if (-not (Complete-TWStatsPing $job) -or (Get-TWSettings).lastStatsPing -ne (Get-Date).ToString('yyyy-MM-dd')) { throw 'khong ghi ngay gui' }
    } finally { $l.Stop() }
    $raw
}

Check 'Tieng Anh: bo dich (mau {0}, nhieu dong, hoa thuong) va file en.json' {
    $wasOn = [LAWindows.I18n]::On
    [LAWindows.I18n]::Clear(); [LAWindows.I18n]::On = $true
    [LAWindows.I18n]::Add('Đã cài {0}/{1} phần mềm', 'Installed {0}/{1} apps'); [LAWindows.I18n]::Add('Sáng', 'Light')
    [LAWindows.I18n]::Add('Giao diện {0} sẽ áp dụng', 'The {0} theme will apply'); [LAWindows.I18n]::Add('Tiếp tục?', 'Continue?')
    [LAWindows.I18n]::Add('Bật', 'On'); [LAWindows.I18n]::Add('bật', 'on')
    $cases = @{ 'Đã cài 3/5 phần mềm' = 'Installed 3/5 apps'; 'Giao diện Sáng sẽ áp dụng' = 'The Light theme will apply'; "Đã cài 1/2 phần mềm`n`nTiếp tục?" = "Installed 1/2 apps`n`nContinue?"; '  • Tiếp tục?' = '  • Continue?'; 'Không có' = 'Không có' }
    foreach ($k in $cases.Keys) { $r = [LAWindows.I18n]::T($k); if ($r -cne $cases[$k]) { throw "'$k' -> '$r'" } }
    if ([LAWindows.I18n]::T('Bật') -cne 'On' -or [LAWindows.I18n]::T('bật') -cne 'on') { throw 'phan biet hoa thuong sai' }
    # File dich: doc duoc, cho trong {..} va so dong khop
    $m = [LAWindows.I18n]::ReadMap((Join-Path $root 'data\lang\en.json'))
    $ph = [regex]'\{\{|\}\}|\{\d+(?:[,:][^}]*)?\}'
    $bad = @(foreach ($k in $m.Keys) { $v = $m[$k]; if (-not $v) { continue }
            if ((@($ph.Matches($k) | ForEach-Object Value | Sort-Object) -join ',') -ne (@($ph.Matches($v) | ForEach-Object Value | Sort-Object) -join ',')) { $k } })
    if ($bad) { throw "cho trong khong khop: $($bad[0])" }
    $done = @($m.Values | Where-Object { $_ }).Count
    [LAWindows.I18n]::Clear(); Initialize-TWLanguage 'vi'
    # Mac dinh tieng Viet (ca khi settings cu ghi 'auto'); chi 'en' moi la tieng Anh
    $st = Get-TWSettings; $old = $st.lang
    foreach ($c in @(@('auto', 'vi'), @('', 'vi'), @('en', 'en'), @('vi', 'vi'))) {
        $st | Add-Member -Force NoteProperty lang $c[0]; Save-TWSettings $st
        if ((Get-TWLangSetting) -ne $c[1]) { throw "lang '$($c[0])' -> '$(Get-TWLangSetting)'" }
    }
    $st | Add-Member -Force NoteProperty lang $old; Save-TWSettings $st
    "en.json: $done/$($m.Count) chuoi da dich"
}

# ---------- 3.0.9 ----------
Check 'Loi tat: doc dung dich ten tieng Viet, khong bao hong nham' {
    $d = Join-Path $sandbox 'Đồ án ễ'; New-Item -ItemType Directory $d | Out-Null
    $t = Join-Path $d 'Báo cáo ễ.txt'; Set-Content -LiteralPath $t 'x'
    $l = Join-Path $sandbox 'a.lnk'; $u = Join-Path $sandbox 'Lối tắt ễ.lnk'
    $sh = New-Object -ComObject Shell.Application; $ws = New-Object -ComObject WScript.Shell
    $k = $ws.CreateShortcut($l); $k.TargetPath = "$env:WINDIR\notepad.exe"; $k.Save()
    $lk = $sh.NameSpace($sandbox).ParseName('a.lnk').GetLink; $lk.Path = $t; $lk.Save()
    Copy-Item -LiteralPath $l -Destination $u
    $got = [LAWindows.Native]::LinkTarget($l); if ($got -ne $t) { throw "dich: $got" }
    if ([LAWindows.Native]::LinkTarget($u) -ne $t) { throw 'ten .lnk tieng Viet' }
    if (Test-TWLocalPathMissing $got) { throw 'bao hong nham' }
    Remove-Item -LiteralPath $t; Test-TWLocalPathMissing $got
}
Check 'Phan sot: ung dung web (PWA) khong keo theo dich vu cua trinh duyet' {
    $chrome = Join-Path $sandbox 'Browser\Application'; New-Item -ItemType Directory $chrome -Force | Out-Null; Set-Content "$chrome\browser.exe" 'x'
    $mk = { param($n, $un, $loc) [pscustomobject]@{ Kind = 'Win32'; Name = $n; Publisher = 'Hang Thu Nghiem XYZ'; InstallLocation = $loc; InnoPath = ''; UninstallString = $un; DisplayIcon = ''; RegistryPath = "HKEY_CURRENT_USER\Software\KhongCo\$n"; PackageName = '' } }
    $web = & $mk 'Web Qwertyuiop' "`"$chrome\browser.exe`" --uninstall-app-id=abc" ''
    if (Get-TWAppInstallDir $web) { throw 'PWA khong co thu muc rieng' }
    $shared = & $mk 'Plugin Qwertyuiop' "`"$chrome\browser.exe`" /u" ''
    $main = & $mk 'Trinh duyet Asdfgh' '' $chrome
    -not @(Find-TWLeftovers $shared @($main) | Where-Object { $_.Path -like "$chrome*" }).Count
}
Check 'Phan sot: thu muc ten khac ten ung dung thi khong tu tick' {
    $d = Join-Path $sandbox 'Vendor\KhoChung'; New-Item -ItemType Directory $d -Force | Out-Null; Set-Content "$d\a.exe" 'x'
    $a = [pscustomobject]@{ Kind = 'Win32'; Name = 'Zxcvbnm Tool'; Publisher = ''; InstallLocation = $d; InnoPath = ''; UninstallString = 'MsiExec.exe /X{0}'; DisplayIcon = ''; RegistryPath = 'HKEY_CURRENT_USER\Software\KhongCo\z'; PackageName = '' }
    $f = @(Find-TWLeftovers $a @() | Where-Object { $_.Path -eq $d })
    $f.Count -eq 1 -and -not $f[0].Selected -and (Test-TWProtectedPath 'D:\Apps') -and (Test-TWProtectedPath 'E:\Program Files (x86)') -and -not (Test-TWProtectedPath 'D:\Apps\Foo')
}
Check 'Don rac: file vua ghi lai sau khi quet thi khong xoa' {
    $d = Join-Path $sandbox 'minage'; New-Item -ItemType Directory $d | Out-Null
    foreach ($n in 'cu.tmp', 'moi.tmp') { Set-Content "$d\$n" 'x'; (Get-Item "$d\$n").LastWriteTime = (Get-Date).AddDays(-3) }
    $j = New-Object LAWindows.DeleteJob; $j.AddRoot($d, $true, 24)
    $j.Files.Add("$d\cu.tmp"); $j.Files.Add("$d\moi.tmp")
    Set-Content "$d\moi.tmp" 'vua ghi'
    Wait-TWJob $j
    $j.Deleted -eq 1 -and (Test-Path "$d\moi.tmp") -and -not (Test-Path "$d\cu.tmp")
}
Check 'Trang thai tinh chinh: file hong thi doc ban truoc' {
    $f = Get-TWStatePath; $had = Test-Path $f; $old = if ($had) { [IO.File]::ReadAllBytes($f) }
    Save-TWState @{ a = 1 }; Save-TWState @{ a = 1; b = 2 }
    [IO.File]::WriteAllText($f, '{ "a": ')
    $s = Read-TWState; $ok = $s['a'] -eq 1
    Remove-Item "$f.bak" -ErrorAction SilentlyContinue; if ($had) { [IO.File]::WriteAllBytes($f, $old) } else { Remove-Item $f }
    $ok
}
Check 'UAC / SmartScreen: muc chat hon mac dinh duoc coi la dat' {
    $r = ((Get-TWTweakDefinitions | Where-Object id -eq 'sec.uac').registry | Where-Object name -eq 'ConsentPromptBehaviorAdmin')
    $c = { param($v) Test-TWRegTarget @{ Exists = $true; Value = $v } $r }
    (& $c 2) -and (& $c 1) -and (& $c 5) -and -not (& $c 0)
}
Check 'Nhat ky khong ghi key day du' { (Hide-TWProductKey 'Installed product key ABCDE-FGHIJ-KLMNO-PQRST-12345 successfully.') -eq 'Installed product key XXXXX-XXXXX-XXXXX-XXXXX-12345 successfully.' }
Check 'Ma loi may in: khong mat ma khi HRESULT > 0x80000000' {
    $e = New-Object Management.Automation.ErrorRecord (New-Object Exception 'loi'), 'HRESULT 0x800706ba,Add-Printer', 'NotSpecified', $null
    (Get-TWPrintErrorCode $e) -eq (ConvertTo-TWErrorCode '0x800706ba')
}
Check 'Dich: chuoi gap trong mau truoc do van dich duoc ve sau' {
    [LAWindows.I18n]::Clear(); [LAWindows.I18n]::On = $true
    [LAWindows.I18n]::Add('Lỗi: {0}', 'Error: {0}'); [LAWindows.I18n]::Add('đang chạy', 'running')
    [void][LAWindows.I18n]::T('Lỗi: Abc: đang chạy'); $r = [LAWindows.I18n]::T('Abc: đang chạy')
    [LAWindows.I18n]::Clear(); Initialize-TWLanguage 'vi'
    if ($r -ne 'Abc: running') { throw $r }; $true
}
Check 'Giao dien: tick dung mot dong van dem dung' {
    $src = [IO.File]::ReadAllText("$root\LAWindows.ps1")
    if ($src -match '(?m)^\s+\$\w+ = Get-(Checked|Targets) ') { throw 'thieu @() quanh Get-Checked / Get-Targets' }
    $o = New-Object LAWindows.TWRow; $o.Selected = $true
    @(@($o) | Where-Object { $_.Selected }).Count -eq 1
}

Check 'Don phien ban cu: don that (gia lap), bo qua ban vua duoc mo' {
    $d = Join-Path $sandbox 'oldver'
    foreach ($v in '1.0.0', '1.1.0', '1.2.0') { New-Item -ItemType Directory "$d\app-$v" -Force | Out-Null; Copy-Item "$env:WINDIR\System32\cmd.exe" "$d\app-$v\lawtest.exe" }
    Get-ChildItem $d -Recurse | ForEach-Object { $_.LastWriteTime = (Get-Date).AddDays(-60); $_.CreationTime = (Get-Date).AddDays(-60) }
    $c = [pscustomobject]@{ id = 'test.old'; name = 'Thu'; special = 'OldVersions'; processes = @(); services = @(); targets = @([pscustomobject]@{ path = $d; prefix = 'app-'; recurse = $true }) }
    $scan = Invoke-TWCleanerScan $c
    if ($scan.Roots.Count -ne 2) { throw "quet duoc $($scan.Roots.Count) thu muc" }
    $p = Start-Process "$d\app-1.1.0\lawtest.exe" -ArgumentList '/c', 'ping -n 30 127.0.0.1 >nul' -WindowStyle Hidden -PassThru
    try { Start-Sleep -Milliseconds 300; $r = Invoke-TWCleanerCleanCore $c $scan } finally { & taskkill.exe /T /F /PID $p.Id 2>$null | Out-Null }
    -not (Test-Path "$d\app-1.0.0\lawtest.exe") -and (Test-Path "$d\app-1.1.0\lawtest.exe") -and (Test-Path "$d\app-1.2.0\lawtest.exe") -and $r.Deleted -eq 1
}
Check 'Don rac: mot muc loi khong lam dung ca luot don' {
    $r = Invoke-TWCleanerClean ([pscustomobject]@{ id = 'x'; name = 'Thu loi'; special = 'OldVersions'; processes = @() }) ([pscustomobject]@{ Blocked = $false; Roots = $null; Files = $null })
    $r.Skipped -and $r.Freed -eq 0 -and $r.Note -like 'Lỗi:*'
}

Check 'Thiet bi: phan loai thieu driver / loi / dang tat' {
    $mk = { param($n, $cl, $code, $hw, $cc, $svc) [pscustomobject]@{ Name = $n; Class = $cl; Maker = ''; Code = $code; Service = $svc; Id = "$($hw)\1"; HardwareIds = @($hw); CompatibleIds = @($cc) } }
    $l = @(Select-TWProblemDevices @(
        (& $mk 'Intel(R) Bluetooth' 'Bluetooth' 22 'USB\VID_8087&PID_0AAA' '' ''),
        (& $mk 'Network Controller' '' 28 'PCI\VEN_8086&DEV_2723&SUBSYS_00848086&REV_1A' 'PCI\CC_028000' ''),
        (& $mk 'Microsoft Basic Display Adapter' 'Display' 0 'PCI\VEN_10DE&DEV_1C82' '' 'BasicDisplay'),
        (& $mk 'Microsoft Basic Display Driver' 'System' 0 'ROOT\BASICDISPLAY' '' 'BasicDisplay'),
        (& $mk 'USB da rut' 'USB' 45 'USB\VID_1111&PID_2222' '' ''),
        (& $mk 'Realtek Audio' 'MEDIA' 10 'HDAUDIO\FUNC_01&VEN_10EC&DEV_0255&SUBSYS_1' '' '')))
    if ($l.Count -ne 4) { throw "so thiet bi: $($l.Count)" }
    $w = $l | Where-Object Code -eq 28
    if ($w.Name -ne 'Card mạng Wi-Fi – Intel (Network Controller)' -or $w.State -ne 'Thiếu driver') { throw "$($w.Name) / $($w.State)" }
    $l[-1].CanEnable -and $l[-1].Rank -eq 3 -and @($l | Where-Object CanEnable).Count -eq 1 -and -not @(Select-TWProblemDevices @()).Count
}
Check 'Thiet bi: lien ket kho driver chi co ma hang + san pham' {
    $u = 'https://www.catalog.update.microsoft.com/Search.aspx?q='
    foreach ($c in @(@('PCI\VEN_8086&DEV_2723&SUBSYS_00848086&REV_1A', 'PCI\VEN_8086&DEV_2723'), @('USB\VID_0BDA&PID_8153&REV_3000', 'USB\VID_0BDA&PID_8153'), @('HDAUDIO\FUNC_01&VEN_10EC&DEV_0255&SUBSYS_1', 'HDAUDIO\VEN_10EC&DEV_0255'), @('ACPI\VEN_INT&DEV_33A1', 'ACPI\VEN_INT&DEV_33A1'), @('ACPI\INT33A1', 'ACPI\INT33A1'))) {
        $g = Get-TWDriverCatalogUrl $c[0]; if ($g -ne $u + [uri]::EscapeDataString($c[1])) { throw "$($c[0]) -> $g" }
    }
    $null -eq (Get-TWDriverCatalogUrl 'ROOT\ABC')
}
Check 'Thiet bi: doc tren may that va bao trong suc khoe' {
    $n = @(Get-TWProblemDevices).Count
    $a = (Get-TWHealthScore @{ DeviceProblems = @('X') }).Items | Where-Object Tab -eq 'TabDevices'
    $b = (Get-TWHealthScore @{ DeviceProblems = @() }).Items | Where-Object Tab -eq 'TabDevices'
    if ($a.Level -ne 'Nên xem' -or $b.Level -ne 'Tốt') { throw "$($a.Level) / $($b.Level)" }
    "$n thiet bi"
}

Check 'Mang: doc nhanh khop voi Windows (card, IP, DNS)' {
    foreach ($a in @(Get-TWNetAdaptersForDns)) {
        $w = Get-NetAdapter -InterfaceIndex $a.ifIndex -ErrorAction Stop
        if ($w.InterfaceGuid -ne $a.InterfaceGuid -or $w.Name -ne $a.Name) { throw "$($a.Name) lech card" }
        $dns = @((Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4).ServerAddresses) -join ','
        if ($dns -ne ($a.Dns -join ',')) { throw "DNS $dns / $($a.Dns -join ',')" }
        if (((Get-NetIPInterface -InterfaceIndex $a.ifIndex -AddressFamily IPv4).Dhcp -eq 'Enabled') -ne $a.Dhcp) { throw 'DHCP lech' }
    }
    $true
}
Check 'O dia: loai o doc nhanh khop voi Get-PhysicalDisk' {
    $l = $env:SystemDrive.Substring(0, 1); $script:TWSsdCache.Remove($l)
    $m = [string](Get-PhysicalDisk | Where-Object { $_.DeviceId -eq [string](Get-Partition -DriveLetter $l).DiskNumber } | Select-Object -First 1).MediaType
    $s = Test-TWPathOnSsd "$l`:\"
    if (($m -eq 'SSD' -and $s -ne $true) -or ($m -eq 'HDD' -and $s -ne $false)) { throw "$m / $s" }
    "$m"
}
Check 'Don rac: khong co file thi khong dung dich vu' {
    $c = [pscustomobject]@{ id = 'x'; name = 'x'; special = ''; processes = @(); services = @('EventLog') }
    $sc = [pscustomobject]@{ Blocked = $false; Files = (New-Object System.Collections.Generic.List[string]); Roots = (New-Object System.Collections.Generic.List[object]) }
    $script:stopHit = 0
    function Stop-Service { $script:stopHit++ }
    try { $r = Invoke-TWCleanerCleanCore $c $sc } finally { Remove-Item function:Stop-Service }
    $script:stopHit -eq 0 -and $r.Deleted -eq 0
}

Check 'Cai dat: ghi muc ung dung, go sach, tu choi thu muc la' {
    $d = Join-Path $sandbox 'pf\LAWindows'; $k = 'HKCU:\Software\LAWindowsTest_Uninst'; $lnk = Join-Path $sandbox 'x.lnk'
    New-Item -ItemType Directory -Path (Join-Path $d 'lib') -Force | Out-Null
    foreach ($f in 'LAWindows.ps1', 'lib\Common.ps1') { Set-Content -LiteralPath (Join-Path $d $f) 'x' }
    Set-Content -LiteralPath (Join-Path $d 'version.txt') '9.8.7'; Set-Content -LiteralPath $lnk 'x'
    try {
        Register-TWInstallEntry $d $k
        $e = Get-ItemProperty -LiteralPath $k
        if ($e.DisplayVersion -ne '9.8.7' -or (Get-TWInstallEntryVersion $k) -ne '9.8.7' -or $e.QuietUninstallString -notlike '*LAWindows-Setup.ps1" -Uninstall -Silent') { throw 'muc ung dung sai' }
        $la = Join-Path $sandbox 'khac'; New-Item -ItemType Directory -Path $la | Out-Null
        $ok = $false; try { Remove-TWInstall -Dir $la -Key $k -Shortcut $lnk -TaskPath '\LAWindowsTestKhongCo\' } catch { $ok = $true }
        if (-not $ok -or -not (Test-Path $la) -or -not (Test-Path $k)) { throw 'thu muc la van bi xoa' }
        Push-Location; $cur = [Environment]::CurrentDirectory
        try { Remove-TWInstall -Dir $d -Key $k -Shortcut $lnk -TaskPath '\LAWindowsTestKhongCo\' } finally { Pop-Location; [Environment]::CurrentDirectory = $cur }
        (-not (Test-Path $d)) -and (-not (Test-Path $k)) -and (-not (Test-Path $lnk))
    } finally { Remove-Item $k -Recurse -Force -ErrorAction SilentlyContinue }
}
Check 'Thong ke: may moi phai hoi truoc roi moi gui' {
    $script:stSave = [pscustomobject]@{}
    function Get-TWUpdateConfig { [pscustomobject]@{ repo = 'x/y'; statsUrl = 'https://127.0.0.1:9/ping' } }
    function Get-TWSettings { $script:stSave }
    function Save-TWSettings($s) { $script:stSave = $s }
    if (-not (Test-TWStatsNeedConsent) -or (Start-TWStatsPing)) { throw 'gui khi chua hoi' }
    Set-TWStatsEnabled $false
    if ((Test-TWStatsNeedConsent) -or (Start-TWStatsPing)) { throw 'da tu choi ma van gui' }
    $script:stSave = [pscustomobject]@{ lastStatsPing = '2026-12-01' }
    -not (Test-TWStatsNeedConsent) -and (Test-TWStatsEnabled)
}

# ---------- Do ben: ghi file, dung giua chung, don nhat ky ----------
Check 'Ghi file an toan: file chinh hong thi doc ban .bak' {
    $f = Join-Path $sandbox 'safe.json'
    Write-TWTextSafe $f '{"a":1}'; Write-TWTextSafe $f '{"a":2}'
    if ((Read-TWJsonSafe $f).a -ne 2) { throw 'khong doc duoc ban moi' }
    [IO.File]::WriteAllText($f, '{"a":')
    if ((Read-TWJsonSafe $f).a -ne 1) { throw 'khong doc duoc ban .bak' }
    $null -eq (Read-TWJsonSafe (Join-Path $sandbox 'khong-co.json'))
}
Check 'Bam Dung: khoi finally cua viec chay nen van chay xong' {
    $f = Join-Path $sandbox 'finally.txt'
    $script:TWCancel = $true
    try { $r = @(Invoke-TWBackground -Arguments @($f) -Script { try { Start-Sleep 20 } finally { [Threading.Thread]::Sleep(600); [IO.File]::WriteAllText($args[0], 'xong') } }) }
    finally { $script:TWCancel = $false }
    # dung truoc khi doan script kip bat dau thi khong co file: thu lai voi luc dung muon hon
    if (-not (Test-Path $f)) {
        $script:t0 = [Diagnostics.Stopwatch]::StartNew()
        $oldPump = ${function:Invoke-TWPump}
        function script:Invoke-TWPump { if ($script:t0.ElapsedMilliseconds -gt 1000) { $script:TWCancel = $true } }
        try { $r = @(Invoke-TWBackground -Arguments @($f) -Script { try { Start-Sleep 20 } finally { [Threading.Thread]::Sleep(600); [IO.File]::WriteAllText($args[0], 'xong') } }) }
        finally { $script:TWCancel = $false; Set-Item function:script:Invoke-TWPump $oldPump }
    }
    $r.Count -eq 0 -and (Test-Path $f)
}
Check 'Don nhat ky cu: chi xoa file cua LAWindows qua han' {
    $d = Join-Path $sandbox 'oldlogs'; New-Item -ItemType Directory $d | Out-Null
    foreach ($n in 'LAWindows_20250101.log', 'winget_abc.log', 'ghi-chu.log', 'LAWindows_20261201.log') { Set-Content (Join-Path $d $n) 'x' }
    foreach ($n in 'LAWindows_20250101.log', 'winget_abc.log', 'ghi-chu.log') { (Get-Item (Join-Path $d $n)).LastWriteTime = (Get-Date).AddDays(-200) }
    Remove-TWOldLogs $d
    ((Get-ChildItem $d | Sort-Object Name | ForEach-Object Name) -join '|') -eq 'ghi-chu.log|LAWindows_20261201.log'
}
Check 'winget: phan biet loi voi khong co ban moi' {
    (Test-TWWingetListOk 0) -and (Test-TWWingetListOk -1978335189) -and -not (Test-TWWingetListOk -1978335217) -and -not (Test-TWWingetListOk 1)
}
Check 'Khoi dong: ung dung Store bat/tat, bo qua ung dung da go' {
    $root = 'HKCU:\Software\LAWindowsTest\AppModel'; $dir = Join-Path $sandbox 'pkg'
    try {
        New-Item -ItemType Directory $dir | Out-Null
        [IO.File]::WriteAllText((Join-Path $dir 'AppxManifest.xml'), '<Package><desktop:StartupTask TaskId="T1" Enabled="false" DisplayName="Chat &amp; Call" /></Package>')
        $pk = "$root\Repository\Packages\Acme.Chat_1.0.0.0_x64__abc123"
        New-Item $pk -Force | Out-Null; Set-ItemProperty $pk PackageRootFolder $dir; Set-ItemProperty $pk DisplayName 'Acme Chat'
        foreach ($p in 'Acme.Chat_abc123\T1', 'Acme.Chat_abc123\Cu', 'Acme.Gone_abc123\T1') { New-Item "$root\SystemAppData\$p" -Force | Out-Null; Set-ItemProperty "$root\SystemAppData\$p" State 2 -Type DWord }
        $i = @(Get-TWStoreStartupItems $root)
        if ($i.Count -ne 1 -or $i[0].Name -ne 'Chat & Call' -or -not $i[0].Enabled) { throw "sai danh sach: $($i.Count) $($i.Name)" }
        if (-not (Set-TWStartupEnabled $i[0] $false) -or @(Get-TWStoreStartupItems $root)[0].Enabled) { throw 'khong tat duoc' }
        if (-not (Set-TWStartupEnabled $i[0] $true) -or -not @(Get-TWStoreStartupItems $root)[0].Enabled) { throw 'khong bat duoc' }
        Set-ItemProperty $i[0].KeyPath State 3 -Type DWord
        -not (Set-TWStartupEnabled @(Get-TWStoreStartupItems $root)[0] $true)
    } finally { Remove-Item 'HKCU:\Software\LAWindowsTest' -Recurse -Force -ErrorAction SilentlyContinue }
}
Check 'May in: trang thai doc san o nen khop voi doc truc tiep' {
    $pre = Get-TWPrintFixProbe
    if (-not $pre) { throw 'khong doc duoc' }
    foreach ($f in @((Get-TWPrintFixData).Fixes)) {
        $a = Get-TWPrintFixStatus $f; $b = Get-TWPrintFixStatus $f $pre
        if ($a.Ok -ne $b.Ok -or $a.Text -ne $b.Text) { throw "$($f.id): $($a.Text) / $($b.Text)" }
    }
    $true
}
Check 'Tien trinh: do o luong nen' {
    $j = New-Object LAWindows.ProcSnapshotJob; $j.SampleMs = 200
    Wait-TWJob $j
    @($j.Result.ToArray() | Where-Object { $_.Id -eq $PID }).Count -eq 1
}

Check 'Dung luong tren 2 GB: khong tinh bang so 32-bit' {
    # [Math]::Max(0, <long>) bi PowerShell hieu la Int32 va bao loi khi so lon hon 2 GB
    $bad = @(foreach ($f in @(Get-ChildItem "$root\LAWindows*.ps1") + @(Get-ChildItem "$root\lib\*.ps1")) {
        Select-String -LiteralPath $f.FullName -Pattern '\[Math\]::(Max|Min)\(\d+, *[^)]*(Size|Freed|Bytes|Available|before|Length)' | ForEach-Object { "$($f.Name):$($_.LineNumber)" }
    })
    if ($bad) { throw ($bad -join ', ') }
    [void](Find-TWDuplicates @($sandbox) 5GB)
    [Math]::Max([long]0, [long](5193060041 - 0)) -eq 5193060041
}

Remove-Item $sandbox -Recurse -Force -ErrorAction SilentlyContinue
Write-Host ''
Write-Host "Ket qua: $script:pass dat, $script:fail loi" -ForegroundColor $(if ($script:fail) { 'Red' } else { 'Green' })
if ($script:fail) { exit 1 }
