# Approximate local preview without installing Jekyll/Ruby.
# Usage: powershell -ExecutionPolicy Bypass -File tools\preview.ps1
param([switch]$Publications)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$rootUrl = 'file:///' + $root.Replace('\', '/')
function Read-Utf8($p) { [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8) }
function Html($s) { [Net.WebUtility]::HtmlEncode($s) }

# Highlights: minimal parser for the flat structure used in _data/highlights.yml
$items = @(); $cur = $null; $link = $null
foreach ($line in (Read-Utf8 "$root\_data\highlights.yml") -split "`r?`n") {
    if ($line -match '^- venue:\s*"?(.*?)"?\s*$') { $cur = @{ venue = $matches[1]; badge = ''; links = @() }; $items += $cur }
    elseif ($line -match '^\s+(badge|title|description):\s*"?(.*?)"?\s*$') { $cur[$matches[1]] = $matches[2] }
    elseif ($line -match '^\s+- name:\s*(.*)$') { $link = @{ name = $matches[1].Trim() }; $cur.links += $link }
    elseif ($line -match '^\s+url:\s*(.*)$') { $link.url = $matches[1].Trim() }
}
$cards = foreach ($i in $items) {
    $links = ($i.links | ForEach-Object { "<a href=""$($_.url)"">$(Html $_.name) &rarr;</a>" }) -join ''
    "<div class=""card""><span class=""venue $($i.badge)"">$(Html $i.venue)</span><h3><a href=""$($i.links[0].url)"">$(Html $i.title)</a></h3><p>$(Html $i.description)</p><div class=""card-links"">$links</div></div>"
}

# Posts: newest first, title from front matter
$posts = Get-ChildItem "$root\_posts" -Filter *.md | Sort-Object Name -Descending | Select-Object -First 10 | ForEach-Object {
    $title = if ((Read-Utf8 $_.FullName) -match '(?m)^title:\s*"?(.*?)"?\s*$') { $matches[1] -replace '\\"', '"' } else { $_.BaseName }
    $date = ([datetime]$_.Name.Substring(0, 10)).ToString('MMM yyyy', [Globalization.CultureInfo]::InvariantCulture)
    "<li><span>$date</span><a href=""#"">$(Html $title)</a></li>"
}

$layout = Read-Utf8 "$root\_layouts\default.html"
$homeFile = 'ievred-preview.html'
$pubFile = 'ievred-publications-preview.html'
function Write-Preview($source, $title, $filename) {
    $index = (Read-Utf8 (Join-Path $root $source)) -replace '(?s)^---.*?---', ''
    $index = [regex]::Replace($index, '(?s)\{%\s*for item in site\.data\.highlights\s*%\}.*?\{%\s*endfor\s*%\}.*?\{%\s*endfor\s*%\}', { param($m) $cards -join "`n" })
    $index = [regex]::Replace($index, '(?s)\{%\s*for post in site\.posts.*?\{%\s*endfor\s*%\}', { param($m) $posts -join "`n" })

    $page = $layout.Replace('{{ page.title }}', "$title (preview)").Replace('{{ content }}', $index).Replace('{{ page.title }}', $title)
    $page = $page.Replace('href="/css/', "href=""$rootUrl/css/").Replace('src="/photo.jpg"', "src=""$rootUrl/photo.jpg""")
    $page = $page.Replace('href="/"', "href=""$homeFile""").Replace('href="/pubs"', "href=""$pubFile""")
    [IO.File]::WriteAllText((Join-Path $env:TEMP $filename), $page, (New-Object Text.UTF8Encoding($false)))
}

Write-Preview 'index.html' 'Ievgen Redko' $homeFile
Write-Preview 'pubs\index.html' 'Publications' $pubFile
$out = Join-Path $env:TEMP $(if ($Publications) { $pubFile } else { $homeFile })
Write-Output $out
if (-not $env:NO_OPEN) { Start-Process $out }
