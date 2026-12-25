# Trich moi chuoi tieng Viet hien thi duoc (ma PowerShell, giao dien XAML, du lieu JSON) vao data\lang\<lang>.json.
# Giu ban dich da co, them khoa moi voi gia tri rong, bo khoa khong con dung. In so chuoi con thieu ban dich.
# Chuoi co bien ("Da cai $ok/$n phan mem") thanh mau "Da cai {0}/{1} phan mem".
# Dung: powershell -File tools\Update-TWLangKeys.ps1 [-Lang en] [-Missing <file>]   (-Missing: ghi cac khoa chua dich ra file JSON)
param([string]$Lang = 'en', [string]$Missing)
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root 'lib\Common.ps1')   # nap LAWindows.Core (doc file dich)
$vi = '[àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴĐ]'
$keys = New-Object 'System.Collections.Generic.SortedSet[string]' ([StringComparer]::Ordinal)
function Add-Key([string]$s) {
    if ($null -eq $s) { return }
    $t = $s.Trim()
    if ($t -match '^\[[^\s]+\]$') { return }   # bieu thuc chinh quy (lop ky tu), khong phai chu hien thi
    if ($t -match $vi -and $t.Length -le 1500) { [void]$keys.Add($t) }
}
function ConvertFrom-TWEscaped([string]$s, [bool]$Here) {
    # Bo ky tu thoat cua chuoi "..." trong PowerShell; ngoac nhon thanh {{ }} (mau dinh dang)
    $sb = New-Object Text.StringBuilder
    for ($i = 0; $i -lt $s.Length; $i++) {
        $c = $s[$i]
        if ($c -eq '`' -and $i + 1 -lt $s.Length) {
            $i++; $n = $s[$i]
            switch -CaseSensitive ($n) { 'n' { [void]$sb.Append("`n") } 'r' { [void]$sb.Append("`r") } 't' { [void]$sb.Append("`t") } '0' { } 'a' { } 'b' { } 'f' { } 'v' { } default { [void]$sb.Append($n) } }
            continue
        }
        if (-not $Here -and $c -eq '"' -and $i + 1 -lt $s.Length -and $s[$i + 1] -eq '"') { [void]$sb.Append('"'); $i++; continue }
        if ($c -eq '{') { [void]$sb.Append('{{'); continue }
        if ($c -eq '}') { [void]$sb.Append('}}'); continue }
        [void]$sb.Append($c)
    }
    return $sb.ToString()
}
function Add-XamlKeys([string]$Text) {
    try { [xml]$x = $Text } catch { return }
    foreach ($el in $x.SelectNodes('//*')) {
        foreach ($a in @($el.Attributes)) { if ($a.Name -in 'Text', 'Content', 'Header', 'ToolTip', 'Title' -and -not $a.Value.StartsWith('{')) { Add-Key $a.Value } }
        if ($el.LocalName -eq 'Setter' -and $el.GetAttribute('Property') -in 'Content', 'Text', 'ToolTip', 'Header' -and -not $el.GetAttribute('Value').StartsWith('{')) { Add-Key $el.GetAttribute('Value') }
        foreach ($n in @($el.ChildNodes)) { if ($n.NodeType -eq 'Text') { Add-Key $n.Value } }
    }
}

# 1. Ma PowerShell
$files = @(Join-Path $root 'LAWindows.ps1') + @(Get-ChildItem (Join-Path $root 'lib') -Filter *.ps1 | ForEach-Object FullName)
foreach ($f in $files) {
    $ast = [Management.Automation.Language.Parser]::ParseFile($f, [ref]$null, [ref]$null)
    foreach ($s in $ast.FindAll({ param($a) $a -is [Management.Automation.Language.StringConstantExpressionAst] -or $a -is [Management.Automation.Language.ExpandableStringExpressionAst] }, $true)) {
        if ($s.Parent -is [Management.Automation.Language.ExpandableStringExpressionAst]) { continue }
        if ($s -is [Management.Automation.Language.StringConstantExpressionAst]) {
            if ($s.Value.TrimStart().StartsWith('<')) { Add-XamlKeys $s.Value; continue }
            if ($s.StringConstantType -eq 'BareWord') { continue }
            Add-Key $s.Value; continue
        }
        # Chuoi co bien -> mau {0} {1}
        $ext = $s.Extent; $text = $ext.Text
        $here = $text.StartsWith('@"')
        $innerStart = if ($here) { $text.IndexOf("`n") + 1 } else { 1 }
        $innerEnd = if ($here) { $text.LastIndexOf("`n") } else { $text.Length - 1 }
        if ($here -and $innerEnd -gt 0 -and $text[$innerEnd - 1] -eq "`r") { $innerEnd-- }
        $out = New-Object Text.StringBuilder; $pos = $innerStart; $i = 0
        foreach ($ne in @($s.NestedExpressions | Sort-Object { $_.Extent.StartOffset })) {
            $a = $ne.Extent.StartOffset - $ext.StartOffset; $b = $ne.Extent.EndOffset - $ext.StartOffset
            if ($a -lt $pos) { continue }
            [void]$out.Append((ConvertFrom-TWEscaped $text.Substring($pos, $a - $pos) $here)); [void]$out.Append("{$i}"); $i++; $pos = $b
        }
        if ($innerEnd -gt $pos) { [void]$out.Append((ConvertFrom-TWEscaped $text.Substring($pos, $innerEnd - $pos) $here)) }
        $k = $out.ToString()
        if ($i -eq 0) { $k = $k.Replace('{{', '{').Replace('}}', '}') }
        Add-Key $k
    }
}

# 2. Du lieu JSON (ten, mo ta, nhom...)
function Add-JsonKeys($o) {
    if ($o -is [string]) { Add-Key $o; return }
    if ($o -is [System.Collections.IEnumerable] -and $o -isnot [string]) { foreach ($x in $o) { Add-JsonKeys $x }; return }
    if ($o -is [psobject]) { foreach ($p in $o.PSObject.Properties) { if ($p.MemberType -eq 'NoteProperty') { Add-JsonKeys $p.Value } } }
}
foreach ($j in Get-ChildItem (Join-Path $root 'data') -Filter *.json) { Add-JsonKeys ([IO.File]::ReadAllText($j.FullName, [Text.Encoding]::UTF8) | ConvertFrom-Json) }

# Chu tieng Viet khong dau hien tren giao dien (khong tu nhan ra duoc)
foreach ($w in 'Cao', 'Pin') { [void]$keys.Add($w) }

# 3. Gop voi ban dich da co
$dir = Join-Path $root 'data\lang'; if (-not (Test-Path $dir)) { New-Item -ItemType Directory $dir | Out-Null }
$file = Join-Path $dir "$Lang.json"
$old = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
if (Test-Path $file) { $m = [LAWindows.I18n]::ReadMap($file); foreach ($k in $m.Keys) { $old[$k] = $m[$k] } }
$res = New-Object 'System.Collections.Specialized.OrderedDictionary'
$miss = New-Object 'System.Collections.Specialized.OrderedDictionary'
foreach ($k in $keys) { $v = if ($old.ContainsKey($k)) { $old[$k] } else { '' }; $res[$k] = $v; if (-not $v) { $miss[$k] = '' } }
# JSON gon, moi khoa mot dong (de so sanh khi sua)
function ConvertTo-TWJsonString([string]$s) {
    $sb = New-Object Text.StringBuilder '"'
    foreach ($c in $s.ToCharArray()) {
        switch ($c) { '"' { [void]$sb.Append('\"') } '\' { [void]$sb.Append('\\') } "`n" { [void]$sb.Append('\n') } "`r" { [void]$sb.Append('\r') } "`t" { [void]$sb.Append('\t') }
            default { if ([int]$c -lt 32) { [void]$sb.Append(('\u{0:x4}' -f [int]$c)) } else { [void]$sb.Append($c) } } }
    }
    return $sb.Append('"').ToString()
}
$lines = foreach ($k in $res.Keys) { '  ' + (ConvertTo-TWJsonString $k) + ': ' + (ConvertTo-TWJsonString $res[$k]) }
[IO.File]::WriteAllText($file, "{`n" + ($lines -join ",`n") + "`n}`n", (New-Object Text.UTF8Encoding $false))
if ($Missing) {
    $ml = foreach ($k in $miss.Keys) { '  ' + (ConvertTo-TWJsonString $k) + ': ""' }
    [IO.File]::WriteAllText($Missing, "{`n" + ($ml -join ",`n") + "`n}`n", (New-Object Text.UTF8Encoding $false))
}
Write-Host ("{0}: {1} chuoi, da dich {2}, con thieu {3}" -f $file, $res.Count, ($res.Count - $miss.Count), $miss.Count)
