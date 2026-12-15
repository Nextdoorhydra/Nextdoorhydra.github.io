#Requires -Version 7.2
<#
  sprite-gifs.ps1 - turn sprite sheets into one GIF per row (ASCII only).

  pwsh -NoProfile -File tools/art/sprite-gifs.ps1 -Manifest <json> -SourceDir <dir> -OutDir <dir> -DataFile <yml> [-UrlBase /assets/...]

  Manifest (JSON, UTF-8):
    { "default_fps": 10,
      "groups": [ { "id": "ally", "label": "..." } ],
      "sheets": [
        { "file": "ally/archer.png", "group": "ally", "name": "...", "hframes": 10, "vframes": 4, "scale": 1,
          "display": 2, "rows": [ { "row": 0, "fps": 5, "fps_source": "godot", "label": "..." } ] },
        { "file": "portrait/knight.png", "group": "portrait", "name": "...", "still": true, "scale": 1 } ] }

  Per sheet: cells = width/hframes x height/vframes. For each row, fully transparent cells are dropped;
  an all-empty row yields nothing, one frame yields a still PNG, 2+ frames yield a looping GIF
  trimmed to the union bounds of its frames. Rows not listed in "rows" use default_fps
  (fps_source "default"). Writes DataFile (YAML) listing every output, in manifest order.
  Tests: tools/tests/test-sprite-gifs.ps1
#>
param(
  [Parameter(Mandatory)][string]$Manifest,
  [Parameter(Mandatory)][string]$SourceDir,
  [Parameter(Mandatory)][string]$OutDir,
  [Parameter(Mandatory)][string]$DataFile,
  [string]$UrlBase = '/assets/images/projects/project-yec'
)
$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false)

function Fail([string]$m) { [Console]::Out.WriteLine("sprite-gifs: ERROR: $m"); exit 1 }
function Invoke-Magick([string[]]$a) {
  $out = & magick @a 2>&1
  if ($LASTEXITCODE -ne 0) { throw ("magick failed: " + (($out | ForEach-Object { "$_" }) -join ' ')) }
  return (($out | ForEach-Object { "$_" }) -join "`n").Trim()
}
function Q([string]$s) { return '"' + ($s -replace '\\', '\\' -replace '"', '\"') + '"' }

try {
  if (-not (Get-Command magick -ErrorAction SilentlyContinue)) { Fail 'ImageMagick 7 (magick) not found' }
  $m = [IO.File]::ReadAllText((Resolve-Path $Manifest), $utf8) | ConvertFrom-Json
  if (-not $m.groups -or -not $m.sheets) { Fail 'manifest needs "groups" and "sheets"' }
  $defFps = if ($m.default_fps) { [double]$m.default_fps } else { 10 }
  $groupIds = @($m.groups | ForEach-Object { $_.id })
  foreach ($s in $m.sheets) {
    foreach ($k in 'file', 'group', 'name') { if (-not $s.$k) { Fail "sheet missing '$k': $($s | ConvertTo-Json -Compress)" } }
    if ($groupIds -notcontains $s.group) { Fail "unknown group '$($s.group)' in $($s.file)" }
    if (-not $s.still -and (-not $s.hframes -or -not $s.vframes)) { Fail "sheet missing hframes/vframes: $($s.file)" }
    if (-not (Test-Path -LiteralPath (Join-Path $SourceDir $s.file))) { Fail "source not found: $($s.file)" }
  }
  New-Item -ItemType Directory -Force $OutDir | Out-Null
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ('sg-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
  New-Item -ItemType Directory $tmp | Out-Null

  $items = @{}   # group id -> list of yaml item strings
  foreach ($g in $groupIds) { $items[$g] = [Collections.Generic.List[string]]::new() }
  $count = 0
  try {
    foreach ($s in $m.sheets) {
      $src = (Resolve-Path -LiteralPath (Join-Path $SourceDir $s.file)).Path
      $base = [IO.Path]::GetFileNameWithoutExtension($s.file).ToLowerInvariant()
      $gdir = Join-Path $OutDir $s.group
      New-Item -ItemType Directory -Force $gdir | Out-Null
      $scale = if ($s.scale) { [double]$s.scale } else { 1 }
      $filter = if ($scale -ge 1) { 'point' } else { 'Lanczos' }
      $pct = ('{0}%' -f [math]::Round($scale * 100, 2))
      $alpha = @('-channel', 'A', '-threshold', '50%', '+channel')
      $k = if ($s.display) { [int]$s.display } else { 1 }   # on-page integer zoom, same for every row of a sheet

      if ($s.still) {
        $name = "$base.png"
        Invoke-Magick (@($src, '-trim', '+repage', '-filter', $filter, '-resize', $pct) + @('-strip', (Join-Path $gdir $name))) | Out-Null
        $wh = Invoke-Magick @('identify', '-format', '%w %h', (Join-Path $gdir $name))
        $w, $h = $wh -split ' '
        $items[$s.group].Add("      - { src: $(Q "$UrlBase/$($s.group)/$name"), name: $(Q $s.name), label: $(Q ''), w: $w, h: $h, frames: 1, fps: 0, fps_source: `"none`", k: $k }")
        $count++; continue
      }

      $dim = Invoke-Magick @('identify', '-format', '%w %h', $src)
      $W, $H = ($dim -split ' ') | ForEach-Object { [int]$_ }
      $cw = [math]::Floor($W / [int]$s.hframes); $ch = [math]::Floor($H / [int]$s.vframes)
      for ($r = 0; $r -lt [int]$s.vframes; $r++) {
        $frames = @()
        for ($c = 0; $c -lt [int]$s.hframes; $c++) {
          $crop = "{0}x{1}+{2}+{3}" -f $cw, $ch, ($c * $cw), ($r * $ch)
          $max = [double](Invoke-Magick @($src, '-crop', $crop, '+repage', '-alpha', 'extract', '-format', '%[fx:maxima]', 'info:'))
          if ($max -le 0.02) { continue }   # empty cell (allow faint stray pixels)
          $f = Join-Path $tmp ("{0}-{1}-{2}.png" -f $base, $r, $c)
          Invoke-Magick @($src, '-crop', $crop, '+repage', $f) | Out-Null
          $frames += $f
        }
        if ($frames.Count -eq 0) { continue }
        $spec = @($s.rows | Where-Object { $_ -and [int]$_.row -eq $r }) | Select-Object -First 1
        $fps = if ($spec -and $spec.fps) { [double]$spec.fps } else { $defFps }
        $fsrc = if ($spec -and $spec.fps -and $spec.fps_source) { [string]$spec.fps_source } else { 'default' }
        $label = if ($spec -and $spec.label) { [string]$spec.label } else { '' }
        if ($frames.Count -eq 1) {
          $name = "$base-row$($r + 1).png"
          Invoke-Magick (@($frames[0], '-trim', '+repage', '-filter', $filter, '-resize', $pct) + $alpha + @('-strip', (Join-Path $gdir $name))) | Out-Null
          $fpsOut = 0; $fsrc = 'none'
        } else {
          $name = "$base-row$($r + 1).gif"
          $delay = [math]::Max(2, [math]::Round(100 / $fps))
          # -trim keeps each frame's offset on the cell canvas; TrimBounds shrinks the canvas to the union
          # of all frames; -coalesce then gives equal-size frames, so the character does not jitter.
          Invoke-Magick (@('-dispose', 'Background', '-delay', "$delay") + $frames + @('-trim', '-layers', 'TrimBounds', '-coalesce', '-filter', $filter, '-resize', $pct) + $alpha + @('-loop', '0', '-layers', 'Optimize', (Join-Path $gdir $name))) | Out-Null
          $fpsOut = $fps
        }
        $out = Join-Path $gdir $name
        $wh = Invoke-Magick @('identify', '-format', '%W %H\n', $out)
        $w, $h = (($wh -split "`n")[0]) -split ' '
        $items[$s.group].Add("      - { src: $(Q "$UrlBase/$($s.group)/$name"), name: $(Q $s.name), label: $(Q $label), w: $w, h: $h, frames: $($frames.Count), fps: $fpsOut, fps_source: $(Q $fsrc), k: $k }")
        $count++
      }
    }
  } finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }

  $sb = [Text.StringBuilder]::new()
  [void]$sb.AppendLine('# Generated by tools/art/sprite-gifs.ps1 - do not edit by hand.')
  if ($m.source) { [void]$sb.AppendLine("source: { repo: $(Q $m.source.repo), sha: $(Q $m.source.sha) }") }
  [void]$sb.AppendLine('groups:')
  foreach ($g in $m.groups) {
    if ($items[$g.id].Count -eq 0) { continue }
    [void]$sb.AppendLine("  - id: $(Q $g.id)")
    [void]$sb.AppendLine("    label: $(Q $g.label)")
    [void]$sb.AppendLine('    items:')
    foreach ($line in $items[$g.id]) { [void]$sb.AppendLine($line) }
  }
  $dataDir = Split-Path -Parent $DataFile
  if ($dataDir) { New-Item -ItemType Directory -Force $dataDir | Out-Null }
  [IO.File]::WriteAllText($DataFile, $sb.ToString().Replace("`r`n", "`n"), $utf8)
  [Console]::Out.WriteLine("sprite-gifs: wrote $count file(s); data: $DataFile")
  exit 0
} catch {
  [Console]::Out.WriteLine("sprite-gifs: ERROR: $($_.Exception.Message)"); exit 1
}
