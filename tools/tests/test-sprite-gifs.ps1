#Requires -Version 7.2
# Smoke tests for tools/art/sprite-gifs.ps1 (synthetic sheets in TEMP; ASCII only).
# pwsh -NoProfile -File tools/tests/test-sprite-gifs.ps1
$ErrorActionPreference = 'Stop'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$SG = Join-Path $Repo 'tools/art/sprite-gifs.ps1'
$T = Join-Path ([IO.Path]::GetTempPath()) ("sg-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
$Src = Join-Path $T 'src'; $Out = Join-Path $T 'out'; $DataPath = Join-Path $T 'data/sprites.yml'
New-Item -ItemType Directory $T, $Src | Out-Null
$utf8 = [Text.UTF8Encoding]::new($false)
$results = @()

function Run([string]$manifest) {
  $out = & pwsh -NoProfile -File $SG -Manifest $manifest -SourceDir $Src -OutDir $Out -DataFile $DataPath -UrlBase '/x' 2>&1
  return @{ Code = $LASTEXITCODE; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
}
function Check([string]$name, $r, [int]$code, [string]$pattern) {
  $ok = ($r.Code -eq $code) -and ($r.Out -match $pattern)
  $script:results += [pscustomobject]@{ Test = $name; Pass = $ok; Exit = $r.Code; Out = (($r.Out -split "`n") | Where-Object { $_.Trim() } | Select-Object -Last 1) }
}
function Assert([string]$name, [bool]$ok, [string]$info) { $script:results += [pscustomobject]@{ Test = $name; Pass = $ok; Exit = ''; Out = $info } }
function Write-Manifest([string]$path, $obj) { [IO.File]::WriteAllText($path, ($obj | ConvertTo-Json -Depth 6), $utf8) }

try {
  # 4x3 grid of 16px cells:
  #   row 0: cells 0 and 1 filled (8x8 squares at different spots), cells 2-3 empty -> GIF, 2 frames
  #   row 1: fully transparent                                                      -> no output
  #   row 2: only cell 0 filled                                                     -> still PNG
  New-Item -ItemType Directory (Join-Path $Src 'g') | Out-Null
  & magick -size 64x48 xc:none -fill red -draw 'rectangle 2,2 9,9' -draw 'rectangle 20,4 27,11' -draw 'rectangle 2,34 9,41' (Join-Path $Src 'g/sheet.png')
  & magick -size 20x10 xc:none -fill blue -draw 'rectangle 3,3 12,8' (Join-Path $Src 'g/still.png')

  $good = @{
    default_fps = 10
    groups = @(@{ id = 'g'; label = 'Group' })
    sheets = @(
      @{ file = 'g/sheet.png'; group = 'g'; name = 'Sheet'; hframes = 4; vframes = 3; scale = 1; display = 2
         rows = @(@{ row = 0; fps = 5; fps_source = 'godot'; label = 'idle' }) },
      @{ file = 'g/still.png'; group = 'g'; name = 'Still'; still = $true; scale = 1 }
    )
  }

  # manifest validation
  $bad = Join-Path $T 'bad1.json'
  Write-Manifest $bad @{ groups = @(@{ id = 'g'; label = 'G' }); sheets = @(@{ file = 'g/sheet.png'; group = 'g'; hframes = 4; vframes = 3 }) }
  Check 'rejects sheet without name' (Run $bad) 1 "missing 'name'"
  Write-Manifest $bad @{ groups = @(@{ id = 'g'; label = 'G' }); sheets = @(@{ file = 'g/sheet.png'; group = 'zz'; name = 'S'; hframes = 4; vframes = 3 }) }
  Check 'rejects unknown group' (Run $bad) 1 "unknown group 'zz'"
  Write-Manifest $bad @{ groups = @(@{ id = 'g'; label = 'G' }); sheets = @(@{ file = 'g/sheet.png'; group = 'g'; name = 'S' }) }
  Check 'rejects sheet without hframes/vframes' (Run $bad) 1 'hframes/vframes'
  Write-Manifest $bad @{ groups = @(@{ id = 'g'; label = 'G' }); sheets = @(@{ file = 'g/none.png'; group = 'g'; name = 'S'; still = $true }) }
  Check 'rejects missing source file' (Run $bad) 1 'source not found'

  # good run
  $gm = Join-Path $T 'good.json'; Write-Manifest $gm $good
  Check 'good manifest runs' (Run $gm) 0 'wrote 3 file\(s\)'
  $row1 = Join-Path $Out 'g/sheet-row1.gif'
  Assert 'row 1 -> GIF' (Test-Path $row1) $row1
  $n = @(& magick identify $row1).Count
  Assert 'trailing empty cells dropped (2 frames)' ($n -eq 2) "frames=$n"
  $wh = (& magick identify -format '%W %H\n' $row1 | Select-Object -First 1)
  Assert 'GIF trimmed to union of frames (10x10)' ($wh -eq '10 10') "canvas=$wh"
  Assert 'fully empty row -> no output' (-not (Get-ChildItem (Join-Path $Out 'g') -Filter 'sheet-row2.*')) 'no sheet-row2.*'
  Assert 'single-frame row -> still PNG' (Test-Path (Join-Path $Out 'g/sheet-row3.png')) 'sheet-row3.png'
  Assert 'still sheet -> PNG' (Test-Path (Join-Path $Out 'g/still.png')) 'still.png'

  # YAML matches outputs 1:1
  $yml = [IO.File]::ReadAllText($DataPath, $utf8)
  $srcs = @([regex]::Matches($yml, 'src: "/x/([^"]+)"') | ForEach-Object { $_.Groups[1].Value })
  $files = @(Get-ChildItem $Out -Recurse -File | ForEach-Object { $_.FullName.Substring($Out.Length + 1) -replace '\\', '/' })
  $same = (@($srcs | Sort-Object) -join ',') -eq (@($files | Sort-Object) -join ',')
  Assert 'YAML entries match output files 1:1' $same ("yaml=" + ($srcs -join ',') + " files=" + ($files -join ','))
  Assert 'fps source recorded (godot)' ($yml -match 'sheet-row1\.gif".*fps: 5, fps_source: "godot"') 'row1 godot 5'
  Assert 'still has fps_source none' ($yml -match 'sheet-row3\.png".*fps_source: "none"') 'row3 none'
  Assert 'display zoom per sheet (k: 2 on every row)' (($yml -match 'sheet-row1\.gif".*k: 2 }') -and ($yml -match 'sheet-row3\.png".*k: 2 }')) 'k 2'
  Assert 'display zoom defaults to 1' ($yml -match 'still\.png".*k: 1 }') 'k 1'

  # row not listed in "rows" uses default fps
  $good.sheets[0].rows = @()
  Write-Manifest $gm $good
  Remove-Item $Out -Recurse -Force
  Check 'unlisted row runs' (Run $gm) 0 'wrote 3'
  $yml = [IO.File]::ReadAllText($DataPath, $utf8)
  Assert 'unlisted row uses default fps' ($yml -match 'sheet-row1\.gif".*fps: 10, fps_source: "default"') 'row1 default 10'
}
finally {
  Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue
}

$results | Format-Table -AutoSize | Out-String -Width 220 | Write-Output
$failed = @($results | Where-Object { -not $_.Pass }).Count
Write-Output ("{0} tests, {1} failed" -f $results.Count, $failed)
exit ([int]($failed -gt 0))
