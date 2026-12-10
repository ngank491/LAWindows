# LAWindows - Cau hinh (profile): luu bo lua chon ra file JSON de dung lai hoac ap dung cho nhieu may.
# File cau hinh chi chua ID/ten - khong chua du lieu ca nhan.

function New-TWProfile {
    param([string]$Name = 'Cấu hình LAWindows', [string[]]$Clean = @(), [string[]]$Tweaks = @(), [string[]]$UninstallStore = @(),
        [string[]]$UninstallWin32 = @(), [string[]]$Install = @())
    return [pscustomobject][ordered]@{
        tool      = 'LAWindows'
        version   = 1
        name      = $Name
        created   = (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')
        clean     = @($Clean | Where-Object { $_ })
        tweaks    = @($Tweaks | Where-Object { $_ })
        uninstall = [pscustomobject][ordered]@{ store = @($UninstallStore | Where-Object { $_ }); win32 = @($UninstallWin32 | Where-Object { $_ }) }
        install   = @($Install | Where-Object { $_ })
    }
}

function Save-TWProfile($Profile, [string]$Path) {
    $Profile | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $Path -Encoding UTF8
    Write-TWLog "Đã lưu cấu hình: $Path" 'OK'
}

function Read-TWProfile([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { throw "Không tìm thấy file cấu hình: $Path" }
    $p = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($p.tool -ne 'LAWindows') { throw 'File này không phải cấu hình LAWindows.' }
    # Chuan hoa: truong thieu thanh mang rong
    $u = $p.uninstall
    return [pscustomobject]@{
        name = [string]$p.name; created = [string]$p.created
        clean = @($p.clean | Where-Object { $_ }); tweaks = @($p.tweaks | Where-Object { $_ })
        uninstallStore = @($u.store | Where-Object { $_ }); uninstallWin32 = @($u.win32 | Where-Object { $_ })
        install = @($p.install | Where-Object { $_ })
    }
}

# Kiem tra ID trong cau hinh co ton tai trong ban LAWindows hien tai khong.
function Test-TWProfile($Profile) {
    $warn = @()
    $cIds = @(Get-TWCleanerDefinitions | ForEach-Object { $_.id })
    $tIds = @(Get-TWTweakDefinitions | ForEach-Object { $_.id })
    $aIds = @(Get-TWAppCatalog | ForEach-Object { $_.id })
    foreach ($x in $Profile.clean) { if ($cIds -notcontains $x) { $warn += "Mục dọn rác không có trên máy này: $x" } }
    foreach ($x in $Profile.tweaks) { if ($tIds -notcontains $x) { $warn += "Tinh chỉnh không áp dụng được trên bản Windows này: $x" } }
    foreach ($x in $Profile.install) { if ($aIds -notcontains $x) { $warn += "Phần mềm ngoài danh mục (vẫn cài bằng winget): $x" } }
    return , $warn
}
