# LAWindows - Toi uu tu dong: goi nhieu buoc (tinh chinh, don rac, go bloatware, dich vu, nguon...) chay mot lan.
# Moi buoc dung lai ham cua cac module khac; tra ve @{ Ok; Note; NeedExplorer }.

function Get-TWPresets { return @(Import-TWJson 'data\presets.json') }

function New-TWStepResult([bool]$Ok, [string]$Note, [bool]$NeedExplorer = $false) {
    return [pscustomobject]@{ Ok = $Ok; Note = $Note; NeedExplorer = $NeedExplorer }
}

function Invoke-TWPresetStep($Step) {
    $admin = Test-TWAdmin
    switch ([string]$Step.type) {
        'tweaks' {
            $defs = @(Get-TWTweakDefinitions)
            $n = 0; $skip = 0; $fail = 0; $explorer = $false
            foreach ($id in @($Step.ids)) {
                $t = $defs | Where-Object { $_.id -eq $id } | Select-Object -First 1
                if (-not $t) { continue }
                $st = Get-TWTweakStatus $t
                if ($st -eq 'Đã áp dụng' -or $st -eq 'Không áp dụng được') { $skip++; continue }
                if (Invoke-TWTweakApply $t) { $n++; if ($t.restartExplorer) { $explorer = $true } } else { $fail++ }
            }
            $note = "Áp dụng $n" + $(if ($skip) { ", $skip đã có sẵn" } else { '' }) + $(if ($fail) { ", $fail lỗi" } else { '' })
            return (New-TWStepResult ($fail -eq 0) $note $explorer)
        }
        'clean' {
            $defs = @(Get-TWCleanerDefinitions)
            $list = if ($Step.ids) { @($defs | Where-Object { @($Step.ids) -contains $_.id }) } else { @($defs | Where-Object { $_.default }) }
            $list = @($list | Where-Object { $admin -or -not $_.admin })
            $freed = [long]0
            foreach ($d in $list) {
                if ($script:TWCancel) { break }
                Set-TWProgress "Đang dọn: $($d.name)"
                $scan = Invoke-TWCleanerScan $d
                $res = Invoke-TWCleanerClean $d $scan
                $freed += $res.Freed
            }
            Write-TWLog "Tối ưu tự động – dọn rác: giải phóng $(Format-TWSize $freed)" 'OK'
            return (New-TWStepResult $true "Giải phóng $(Format-TWSize $freed)")
        }
        'bloat' {
            $apps = @((Get-TWInstalledApps -IncludeStore) | ForEach-Object { $_ } | Where-Object { $_.Kind -eq 'Store' -and $_.Bloat -and -not $_.Protected })
            if (-not $apps) { return (New-TWStepResult $true 'Không còn bloatware') }
            $ok = 0
            foreach ($a in $apps) {
                if ($script:TWCancel) { break }
                Set-TWProgress "Đang gỡ: $($a.Name)"
                $r = Uninstall-TWApp -App $a -Quiet $true
                if ($r.Success) { $ok++ }
            }
            return (New-TWStepResult ($ok -eq $apps.Count) "Đã gỡ $ok/$($apps.Count) ứng dụng")
        }
        'services' {
            if (-not $admin) { return (New-TWStepResult $false 'Cần quyền Administrator') }
            $hdd = $null; try { $ssd = Test-TWPathOnSsd $env:SystemDrive; if ($null -ne $ssd) { $hdd = -not $ssd } } catch {}
            $items = @(Get-TWServiceList -SystemIsHdd $hdd | Where-Object { $_.Recommended -and $_.Mode -ne 'disabled' -and (-not $Step.ids -or @($Step.ids) -contains $_.Name) })
            if (-not $items) { return (New-TWStepResult $true $(if ($Step.ids) { 'Không cần tắt trên máy này' } else { 'Không còn dịch vụ cần tắt' })) }
            $ok = 0
            foreach ($s in $items) { try { if (Disable-TWService $s) { $ok++ } } catch { Write-TWLog "$($s.Title): $($_.Exception.Message)" 'WARN' } }
            return (New-TWStepResult ($ok -eq $items.Count) "Đã tắt $ok/$($items.Count) dịch vụ")
        }
        'power' {
            if ($Step.plan -eq 'ultimate' -and -not (Test-TWHasBattery)) {
                $prev = Get-TWActivePowerScheme
                $g = Add-TWUltimatePlan   # dung lai neu da co
                Set-TWPowerPlan $g
                # De nut Hoan tac cua "Dung che do nguon Hieu suat cao" tra ve dung che do truoc do
                $state = Read-TWState
                if (-not $state.ContainsKey('power|previous') -and $prev -ne $g) { $state['power|previous'] = $prev }
                $state['power|applied'] = $g; Save-TWState $state
                return (New-TWStepResult $true 'Hiệu suất tối đa')
            }
            $t = Get-TWTweakDefinitions | Where-Object { $_.id -eq 'perf.powerplan' } | Select-Object -First 1
            if ((Get-TWTweakStatus $t) -eq 'Đã áp dụng') { return (New-TWStepResult $true 'Đã dùng Hiệu suất cao') }
            $ok = Invoke-TWTweakApply $t
            return (New-TWStepResult $ok $(if ($ok) { 'Hiệu suất cao' } else { 'Máy không có chế độ Hiệu suất cao' }))
        }
        'dns' {
            & ipconfig.exe /flushdns | Out-Null
            return (New-TWStepResult ($LASTEXITCODE -eq 0) 'Đã xóa')
        }
        'trim' {
            $load = [int](Get-TWMemoryStatus).Load
            if ($load -lt 70) { return (New-TWStepResult $true "RAM còn nhiều (đang dùng $load %), không cần thu gọn") }
            $r = Invoke-TWTrimMemory
            return (New-TWStepResult $true "RAM trống thêm $(Format-TWSize $r.Freed)")
        }
        'firewall' {
            Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True -ErrorAction Stop
            Write-TWLog 'Đã bật Windows Firewall cho mọi loại mạng' 'OK'
            return (New-TWStepResult $true 'Đã bật')
        }
        'defender' {
            if (-not (Get-Command Update-MpSignature -ErrorAction SilentlyContinue)) { return (New-TWStepResult $true 'Máy không dùng Windows Defender') }
            $st = $null; try { $st = Get-MpComputerStatus -ErrorAction Stop } catch {}
            if ($st -and -not $st.AntivirusEnabled) { return (New-TWStepResult $true 'Defender đang tắt (có phần mềm diệt virus khác)') }
            $r = @(Invoke-TWBackground -Script { try { Update-MpSignature -ErrorAction Stop; 'ok' } catch { $_.Exception.Message } } -Status 'Đang cập nhật Windows Defender…')
            $ok = ($r -contains 'ok')
            if ($ok) { Write-TWLog 'Đã cập nhật mẫu nhận diện Windows Defender' 'OK' } else { Write-TWLog "Cập nhật Defender lỗi: $($r -join ' ')" 'WARN' }
            return (New-TWStepResult $ok $(if ($ok) { 'Đã cập nhật' } else { 'Không cập nhật được – xem Nhật ký' }))
        }
        default { return (New-TWStepResult $false "Không rõ loại bước '$($Step.type)'") }
    }
}
