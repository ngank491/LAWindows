# Boc TT quanh cac phep gan chu truc tiep vao giao dien ($x.Text / .Content / .ToolTip / .Header / .Title = ...)
# de chuoi do duoc dich khi chon tieng Anh. Chay lai nhieu lan khong sao (bo qua cho da co TT).
# Dung: powershell -File tools\Add-TWTranslateCalls.ps1 [-WhatIf]
param([switch]$WhatIf)
$root = Split-Path -Parent $PSScriptRoot
$files = @(Join-Path $root 'LAWindows.ps1') + @(Get-ChildItem (Join-Path $root 'lib') -Filter *.ps1 | ForEach-Object FullName)
$props = 'Text', 'Content', 'ToolTip', 'Header', 'Title'
$total = 0
# O nhap lieu (TextBox / PasswordBox / ComboBox sua duoc) giu nguyen gia tri: lay ten tu XAML
$inputs = @{}
$main = [IO.File]::ReadAllText((Join-Path $root 'LAWindows.ps1'), [Text.Encoding]::UTF8)
foreach ($m in [regex]::Matches($main, '<(TextBox|PasswordBox|ComboBox)\b[^>]*?\bName="(\w+)"')) { $inputs[$m.Groups[2].Value] = $true }
foreach ($f in $files) {
    $src = [IO.File]::ReadAllText($f, [Text.Encoding]::UTF8)
    $errs = $null
    $ast = [Management.Automation.Language.Parser]::ParseInput($src, [ref]$null, [ref]$errs)
    if ($errs) { Write-Host "Bo qua $f (loi cu phap)"; continue }
    $sites = @($ast.FindAll({ param($a)
                $a -is [Management.Automation.Language.AssignmentStatementAst] -and
                $a.Operator -eq 'Equals' -and
                $a.Left -is [Management.Automation.Language.MemberExpressionAst] -and
                "$($a.Left.Member)" -in $props
            }, $true))
    $edits = foreach ($s in $sites) {
        $r = $s.Right.Extent.Text
        $target = $s.Left.Expression.Extent.Text
        if ($target -match '^\$ui\.(\w+)$' -and $inputs.ContainsKey($Matches[1])) { continue }
        if ($target -match '^\$ui\[' ) { continue }
        if ($r -match '^\s*TT\b') { continue }
        if ($r -match '^\s*(\$null|\$true|\$false|\d+|\[string\]\[char\]0x[0-9A-Fa-f]+)\s*$') { continue }
        # Chi boc khi ve phai co chuoi hoac bien (khong boc phep gan doi tuong giao dien ro rang)
        if ($r -match '^\s*\$(sp|panel|grid|stack|dock|border|b|img|tb|row)\s*$') { continue }
        [pscustomobject]@{ Start = $s.Right.Extent.StartOffset; End = $s.Right.Extent.EndOffset; Text = "TT `$($r)" }
    }
    $edits = @($edits | Sort-Object Start -Descending)
    if (-not $edits) { continue }
    $sb = New-Object Text.StringBuilder $src
    foreach ($e in $edits) { [void]$sb.Remove($e.Start, $e.End - $e.Start); [void]$sb.Insert($e.Start, $e.Text) }
    $new = $sb.ToString()
    $null = [Management.Automation.Language.Parser]::ParseInput($new, [ref]$null, [ref]$errs)
    if ($errs) { Write-Host "LOI sau khi sua $f : $($errs[0].Message) @ $($errs[0].Extent.StartLineNumber)" -ForegroundColor Red; continue }
    $total += $edits.Count
    Write-Host ("{0,-28} {1} cho" -f (Split-Path -Leaf $f), $edits.Count)
    if (-not $WhatIf) { [IO.File]::WriteAllText($f, $new, (New-Object Text.UTF8Encoding $true)) }
}
Write-Host "Tong: $total cho"
