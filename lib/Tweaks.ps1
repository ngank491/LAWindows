# LAWindows - Tinh chinh Windows. Moi tinh chinh: kiem tra trang thai, ap dung, hoan tac.
# Gia tri goc duoc ghi lai truoc lan ap dung dau tien de hoan tac dung nhu ban dau.

$script:TWTweakFile = 'data\tweaks.json'
$script:TWServiceStartMap = @{ 'auto' = 2; 'delayed-auto' = 2; 'demand' = 3; 'disabled' = 4 }

function Get-TWTweakDefinitions {
    $defs = Import-TWJson $script:TWTweakFile
    $build = Get-TWWindowsBuild
    return @($defs | Where-Object { (-not $_.minBuild -or $build -ge [int]$_.minBuild) -and (-not $_.maxBuild -or $build -le [int]$_.maxBuild) })
}

function Get-TWRegValue([string]$Path, [string]$Name) {
    try {
        $k = Get-Item -LiteralPath $Path -ErrorAction Stop
        if ($k.GetValueNames() -contains $Name -or ($Name -eq '' -and $null -ne $k.GetValue(''))) {
            return @{ Exists = $true; Value = $k.GetValue($Name, $null, 'DoNotExpandEnvironmentNames'); Type = [string]$k.GetValueKind($Name) }
        }
    } catch {}
    return @{ Exists = $false; Value = $null; Type = $null }
}

function Set-TWRegValue([string]$Path, [string]$Name, $Value, [string]$Type) {
    if (-not (Test-Path -LiteralPath $Path)) { New-Item -Path $Path -Force -ErrorAction Stop | Out-Null }
    $n = if ($Name -eq '') { '(default)' } else { $Name }
    if ($Type -eq 'Binary') { $Value = [byte[]]@($Value) }
    elseif ($Type -eq 'DWord') { $Value = [int]$Value }
    elseif ($Type -eq 'QWord') { $Value = [long]$Value }
    elseif ($Type -eq 'MultiString') { $Value = [string[]]@($Value) }
    Set-ItemProperty -LiteralPath $Path -Name $n -Value $Value -Type $Type -ErrorAction Stop
}

function Remove-TWRegValue([string]$Path, [string]$Name) {
    if (-not (Test-Path -LiteralPath $Path)) { return }
    $n = if ($Name -eq '') { '(default)' } else { $Name }
    Remove-ItemProperty -LiteralPath $Path -Name $n -ErrorAction SilentlyContinue
}

function Test-TWValueEqual($Current, $Target, [string]$Type) {
    if ($null -eq $Current) { return $false }
    switch ($Type) {
        'DWord' { return ([long]$Current -eq [long]$Target) }
        'QWord' { return ([long]$Current -eq [long]$Target) }
        'Binary' { return ((@($Current) -join ',') -eq (@($Target) -join ',')) }
        # Danh sach: du khi moi muc can co deu co mat (nguoi dung / chinh sach cong ty co the them muc khac)
        'MultiString' { foreach ($t in @($Target)) { if (@($Current) -notcontains $t) { return $false } }; return $true }
        default { return ([string]$Current -eq [string]$Target) }
    }
}

function Get-TWServiceStart([string]$Name) {
    $p = "HKLM:\SYSTEM\CurrentControlSet\Services\$Name"
    if (-not (Test-Path -LiteralPath $p)) { return $null }
    $k = Get-Item -LiteralPath $p
    return @{ Start = [int]$k.GetValue('Start', 3); Delayed = [int]$k.GetValue('DelayedAutostart', 0) }
}

function Set-TWServiceStart([string]$Name, [string]$Mode) {
    $out = & sc.exe config $Name start= $Mode 2>&1
    if ($LASTEXITCODE -ne 0) { throw "sc.exe config $Name start= $Mode lỗi: $out" }
    if ($Mode -eq 'disabled') { Stop-Service -Name $Name -Force -ErrorAction SilentlyContinue }
}

function Get-TWActivePowerScheme {
    $o = (& powercfg.exe /getactivescheme) -join ' '
    if ($o -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') { return $Matches[1].ToLowerInvariant() }
    return $null
}

# Gia tri dang co da dat muc tieu chua. 'accept': cac muc khac cung duoc coi la dat (vd UAC "luon hoi" chat hon mac dinh).
function Test-TWRegTarget($Cur, $R) {
    if (-not $Cur.Exists) { return $false }
    if (Test-TWValueEqual $Cur.Value $R.value $R.type) { return $true }
    foreach ($a in @($R.accept)) { if ($null -ne $a -and (Test-TWValueEqual $Cur.Value $a $R.type)) { return $true } }
    return $false
}
# LAWindows co luu gia tri goc cua tinh chinh nay khong (= da tung ap dung, hoan tac chinh xac duoc)
function Test-TWTweakHasState($Tweak) {
    $state = Read-TWState
    if ($Tweak.handler -eq 'PowerPlan') { return $state.ContainsKey('power|previous') }
    if ($Tweak.handler -eq 'Hibernate') { return $state.ContainsKey('hibernate|previous') }
    foreach ($r in @($Tweak.registry)) { if ($r -and $state.ContainsKey("reg|$($r.path)|$($r.name)")) { return $true } }
    foreach ($s in @($Tweak.services)) { if ($s -and $state.ContainsKey("svc|$($s.name)")) { return $true } }
    return $false
}

# ---------- Trang thai ----------
# Tra ve: 'Đã áp dụng' | 'Chưa áp dụng' | 'Một phần'
# $State: truyen vao khi kiem tra ca danh sach de khong doc lai file trang thai cho tung muc
function Get-TWTweakStatus($Tweak, $State = $null) {
    if ($null -eq $State) { $State = Read-TWState }
    if ($Tweak.handler -eq 'PowerPlan') {
        $active = Get-TWActivePowerScheme
        $applied = $State['power|applied']
        if ($active -eq '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c' -or $active -eq 'e9a42b02-d5df-448d-aa00-03f14749eb61' -or ($applied -and $active -eq $applied)) { return 'Đã áp dụng' }
        return 'Chưa áp dụng'
    }
    if ($Tweak.handler -eq 'Hibernate') {
        $v = Get-TWRegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled'
        if ($v.Exists -and [int]$v.Value -eq 0) { return 'Đã áp dụng' }
        return 'Chưa áp dụng'
    }
    $total = 0; $ok = 0
    foreach ($r in @($Tweak.registry)) {
        if (-not $r) { continue }
        $total++
        $cur = Get-TWRegValue $r.path $r.name
        if (Test-TWRegTarget $cur $r) { $ok++ }
    }
    foreach ($s in @($Tweak.services)) {
        if (-not $s) { continue }
        $cur = Get-TWServiceStart $s.name
        if ($null -eq $cur) { continue } # dich vu khong ton tai tren ban Windows nay
        $total++
        if ($cur.Start -eq $script:TWServiceStartMap[$s.start]) { $ok++ }
    }
    if ($total -eq 0) { return 'Không áp dụng được' }
    if ($ok -eq $total) { return 'Đã áp dụng' }
    if ($ok -eq 0) { return 'Chưa áp dụng' }
    return 'Một phần'
}

# ---------- Ap dung ----------
function Invoke-TWTweakApply($Tweak) {
    $state = Read-TWState
    $errors = @()
    try {
        switch ($Tweak.handler) {
            'PowerPlan' {
                if (-not $state.ContainsKey('power|previous')) { $state['power|previous'] = Get-TWActivePowerScheme }
                $list = (& powercfg.exe /list) -join "`n"
                $target = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
                $prevCopy = $(if ($state['power|highcopy']) { $state['power|highcopy'] } else { $state['power|applied'] })
                if ($list -notmatch $target -and $prevCopy -and $list -match $prevCopy) { $target = $prevCopy }   # dung lai ban sao da tao, khong nhan ban them
                elseif ($list -notmatch $target) {
                    $dup = (& powercfg.exe /duplicatescheme $target) -join ' '
                    if ($dup -match '([0-9a-fA-F]{8}-[0-9a-fA-F\-]{27})') { $target = $Matches[1].ToLowerInvariant(); $state['power|highcopy'] = $target } else { throw 'Máy không có chế độ Hiệu suất cao (thường gặp trên laptop Modern Standby)' }
                }
                & powercfg.exe /setactive $target | Out-Null
                if ($LASTEXITCODE -ne 0) { throw "powercfg /setactive $target lỗi (mã $LASTEXITCODE)" }
                $state['power|applied'] = $target
            }
            'Hibernate' {
                if (-not $state.ContainsKey('hibernate|previous')) {
                    $hv = Get-TWRegValue 'HKLM:\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled'
                    $state['hibernate|previous'] = -not ($hv.Exists -and [int]$hv.Value -eq 0)
                }
                & powercfg.exe /hibernate off | Out-Null
                if ($LASTEXITCODE -ne 0) { throw 'powercfg /hibernate off lỗi' }
            }
            default {
                foreach ($r in @($Tweak.registry)) {
                    if (-not $r) { continue }
                    $key = "reg|$($r.path)|$($r.name)"
                    $cur = Get-TWRegValue $r.path $r.name
                    if (-not $state.ContainsKey($key)) {
                        $val = $cur.Value; if ($val -is [byte[]]) { $val = @($val | ForEach-Object { [int]$_ }) }
                        $state[$key] = @{ exists = $cur.Exists; value = $val; type = $cur.Type }
                    }
                    if ($r.accept -and (Test-TWRegTarget $cur $r)) { continue }   # dang o muc dat (hoac chat hon): giu nguyen
                    $val = $r.value
                    if ($r.type -eq 'MultiString') {
                        # Gop vao danh sach dang co thay vi ghi de (giu muc do nguoi dung / chinh sach cong ty them)
                        $have = @((Get-TWRegValue $r.path $r.name).Value | Where-Object { $_ })
                        $val = [string[]]@($have + @($r.value | Where-Object { $have -notcontains $_ }))
                    }
                    try { Set-TWRegValue $r.path $r.name $val $r.type }
                    catch {
                        if ((Test-TWAdmin) -and $_.Exception -is [UnauthorizedAccessException]) { $errors += "Windows khóa mục $($r.name), chỉ đổi được trong Cài đặt của Windows" }
                        else { $errors += "$($r.path)\$($r.name): $($_.Exception.Message)" }
                    }
                }
                foreach ($s in @($Tweak.services)) {
                    if (-not $s) { continue }
                    $cur = Get-TWServiceStart $s.name
                    if ($null -eq $cur) { continue }
                    $key = "svc|$($s.name)"
                    if (-not $state.ContainsKey($key)) { $state[$key] = @{ start = $cur.Start; delayed = $cur.Delayed } }
                    try { Set-TWServiceStart $s.name $s.start } catch { $errors += $_.Exception.Message }
                }
            }
        }
    } catch { $errors += $_.Exception.Message }
    Save-TWState $state
    if ($errors.Count) { Write-TWLog ("Áp dụng '{0}' có lỗi: {1}" -f $Tweak.name, ($errors -join ' | ')) 'ERROR'; return $false }
    Write-TWLog "Đã áp dụng: $($Tweak.name)" 'OK'
    return $true
}

# ---------- Hoan tac ----------
function Invoke-TWTweakRevert($Tweak) {
    $state = Read-TWState
    $errors = @()
    try {
        switch ($Tweak.handler) {
            'PowerPlan' {
                $prev = $state['power|previous']
                if (-not $prev) { $prev = '381b4222-f694-41f0-9685-ff5bb260df2e' } # Balanced
                & powercfg.exe /setactive $prev 2>&1 | Out-Null
                if ($LASTEXITCODE -ne 0) { & powercfg.exe /setactive '381b4222-f694-41f0-9685-ff5bb260df2e' 2>&1 | Out-Null }   # che do cu da bi xoa: ve Balanced
                if ($LASTEXITCODE -ne 0) { throw "powercfg /setactive $prev lỗi (mã $LASTEXITCODE)" }
                $state.Remove('power|previous'); $state.Remove('power|applied')
            }
            'Hibernate' {
                # Chi bat lai khi truoc khi ap dung may dang bat ngu dong (khong ghi nhan = mac dinh Windows la bat)
                $wasOn = if ($state.ContainsKey('hibernate|previous')) { [bool]$state['hibernate|previous'] } else { $true }
                if ($wasOn) { & powercfg.exe /hibernate on | Out-Null }
                $state.Remove('hibernate|previous')
            }
            default {
                foreach ($r in @($Tweak.registry)) {
                    if (-not $r) { continue }
                    $key = "reg|$($r.path)|$($r.name)"
                    try {
                        if ($state.ContainsKey($key)) {
                            $orig = $state[$key]
                            if ($orig.exists) { Set-TWRegValue $r.path $r.name $orig.value $(if ($orig.type) { $orig.type } else { $r.type }) }
                            else { Remove-TWRegValue $r.path $r.name }
                            $state.Remove($key)
                        } elseif ($null -eq $r.default) { Remove-TWRegValue $r.path $r.name }
                        else { Set-TWRegValue $r.path $r.name $r.default $r.type }
                    } catch { $errors += "$($r.path)\$($r.name): $($_.Exception.Message)" }
                }
                foreach ($kp in @($Tweak.deleteKeysOnRevert)) {
                    if ($kp -and (Test-Path -LiteralPath $kp)) { Remove-Item -LiteralPath $kp -Recurse -Force -ErrorAction SilentlyContinue }
                }
                foreach ($s in @($Tweak.services)) {
                    if (-not $s) { continue }
                    if ($null -eq (Get-TWServiceStart $s.name)) { continue }
                    $key = "svc|$($s.name)"
                    $mode = $s.default
                    if ($state.ContainsKey($key)) {
                        $o = $state[$key]
                        $mode = switch ([int]$o.start) { 2 { if ([int]$o.delayed -eq 1) { 'delayed-auto' } else { 'auto' } } 3 { 'demand' } 4 { 'disabled' } default { $s.default } }
                        $state.Remove($key)
                    }
                    try { Set-TWServiceStart $s.name $mode; if ($mode -ne 'disabled' -and $mode -ne 'demand') { Start-Service -Name $s.name -ErrorAction SilentlyContinue } } catch { $errors += $_.Exception.Message }
                }
            }
        }
    } catch { $errors += $_.Exception.Message }
    Save-TWState $state
    if ($errors.Count) { Write-TWLog ("Hoàn tác '{0}' có lỗi: {1}" -f $Tweak.name, ($errors -join ' | ')) 'ERROR'; return $false }
    Write-TWLog "Đã hoàn tác: $($Tweak.name)" 'OK'
    return $true
}

# Ban 2.2.0 tro ve truoc: tinh chinh "Khong cho ung dung Store chay nen" chan ca Snipping Tool nen phim PrintScreen khong chup duoc.
# Neu LAWindows da ap dung tinh chinh do, them Snipping Tool vao danh sach duoc chay nen. Can quyen admin.
$script:TWSnipPfn = 'Microsoft.ScreenSketch_8wekyb3d8bbwe'
$script:TWAppPrivacy = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy'
function Repair-TWBackgroundAppsPolicy {
    param([switch]$Force)
    if (-not (Test-TWAdmin)) { return $false }
    if (-not $Force -and -not (Read-TWState).ContainsKey("reg|$script:TWAppPrivacy|LetAppsRunInBackground")) { return $false }
    $deny = Get-TWRegValue $script:TWAppPrivacy 'LetAppsRunInBackground'
    if (-not $deny.Exists -or [int]$deny.Value -ne 2) { return $false }
    $allow = Get-TWRegValue $script:TWAppPrivacy 'LetAppsRunInBackground_ForceAllowTheseApps'
    $list = @(@($allow.Value) | Where-Object { $_ })
    if ($list -contains $script:TWSnipPfn) { return $false }
    Set-TWRegValue $script:TWAppPrivacy 'LetAppsRunInBackground_ForceAllowTheseApps' ([string[]]($list + $script:TWSnipPfn)) 'MultiString'
    Write-TWLog 'Đã cho Snipping Tool chạy nền để phím PrintScreen chụp màn hình được' 'OK'
    return $true
}

function Restart-TWExplorer {
    Write-TWLog 'Khởi động lại File Explorer'
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Milliseconds 800
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
}
