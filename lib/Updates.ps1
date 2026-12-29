# LAWindows - Cap nhat phan mem da cai bang winget (liet ke ban moi, cap nhat tung goi da chon).

# Doc bang ket qua cua "winget upgrade": vi tri cot lay tu dong tieu de (dong ngay tren dong gach ngang).
function ConvertFrom-TWWingetTable([string[]]$Lines) {
    $result = New-Object System.Collections.Generic.List[object]
    $sep = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) { if ($Lines[$i] -match '^-{20,}\s*$') { $sep = $i; break } }
    if ($sep -lt 1) { return , $result }
    $header = ($Lines[$sep - 1] -split "`r")[-1]
    $starts = @([regex]::Matches($header, '(?<=^|\s)\S') | ForEach-Object { $_.Index })
    if ($starts.Count -lt 4) { return , $result }
    for ($i = $sep + 1; $i -lt $Lines.Count; $i++) {
        $line = $Lines[$i].TrimEnd()
        if ($line.Length -le $starts[3]) { break }   # het bang (dong tong ket, dong trong)
        $cols = for ($c = 0; $c -lt $starts.Count; $c++) {
            $a = $starts[$c]; $b = if ($c + 1 -lt $starts.Count) { $starts[$c + 1] } else { $line.Length }
            if ($a -ge $line.Length) { '' } else { $line.Substring($a, [Math]::Min($b, $line.Length) - $a).Trim() }
        }
        if (-not $cols[1] -or $cols[1] -notmatch '^[\w\-\.\+]+$') { continue }
        $result.Add([pscustomobject]@{ Name = $cols[0].TrimEnd([char]0x2026); Id = $cols[1]; Version = $cols[2]; Available = $cols[3] })
    }
    return , $result
}

# 0: xong; 0x8A15002B: khong co ban moi; 0x8A150014: khong co goi nao khop
function Test-TWWingetListOk($Code) { return ($null -eq $Code -or [int]$Code -in 0, -1978335189, -1978335212) }
function Get-TWWingetUpgrades {
    $winget = Get-TWWingetPath
    if (-not $winget) { throw 'Máy chưa có winget.' }
    $out = Join-Path $script:TWDataDir ('logs\winget_upgrade_list_{0:yyyyMMdd_HHmmss}.txt' -f (Get-Date))
    $p = Start-Process -FilePath $winget -ArgumentList 'upgrade --source winget --accept-source-agreements --disable-interactivity' -PassThru -WindowStyle Hidden -RedirectStandardOutput $out
    $null = $p.Handle   # PowerShell 5.1: giu handle de doc duoc ExitCode
    while (-not $p.HasExited) {
        if ($script:TWCancel) { try { $p.Kill() } catch {}; return @() }
        Start-Sleep -Milliseconds 100; Set-TWProgress 'Đang hỏi winget danh sách bản cập nhật (10–30 giây)…'
    }
    # Mo kieu dung chung: tien trinh con cua winget co the con giu file mot luc sau khi thoat
    $fs = New-Object IO.FileStream $out, 'Open', 'Read', 'ReadWrite, Delete'
    $rd = New-Object IO.StreamReader $fs, ([Text.Encoding]::UTF8)
    try { $lines = [string[]]($rd.ReadToEnd() -split "`r?`n") } finally { $rd.Dispose() }
    Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue
    $list = @(ConvertFrom-TWWingetTable $lines | ForEach-Object { $_ })
    # Bang trong ma winget bao loi (mat mang, nguon hong...): khong duoc hieu la 'moi phan mem deu moi nhat'
    $p.WaitForExit(); $code = $p.ExitCode
    if (-not $list.Count -and -not (Test-TWWingetListOk $code)) { throw ('winget không đọc được danh sách bản cập nhật (mã 0x{0:X8}). Kiểm tra kết nối Internet rồi thử lại.' -f [int]$code) }
    return $list
}
