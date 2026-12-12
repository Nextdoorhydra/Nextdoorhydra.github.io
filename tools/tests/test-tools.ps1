#Requires -Version 7.2
# Tests for tools/checkpoint.ps1 and tools/check-forbidden.ps1 (PLAN.md sections 8-9).
# pwsh -NoProfile -File tools/tests/test-tools.ps1      (throwaway repos in TEMP; ASCII only)
$ErrorActionPreference = 'Stop'
$Repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$CP = Join-Path $Repo 'tools/checkpoint.ps1'
$CF = Join-Path $Repo 'tools/check-forbidden.ps1'
$T = Join-Path ([IO.Path]::GetTempPath()) ("tools-test-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory $T | Out-Null
$env:GIT_TERMINAL_PROMPT = '0'
if (-not (Get-Command pdftotext -ErrorAction SilentlyContinue)) { $env:Path += ';C:\Program Files\Git\mingw64\bin' }
$Term = 'ZZ-SECRET-TERM-42'
$Terms = Join-Path $T 'terms.txt'
[IO.File]::WriteAllText($Terms, "# test`n$Term`n", [Text.UTF8Encoding]::new($false))
$env:FORBIDDEN_TERMS_FILE = $Terms
$results = @()

function G([string]$dir) { $ErrorActionPreference = 'Continue'; & git -C $dir @args 2>&1 | Out-Null; if ($LASTEXITCODE -ne 0) { throw "git $args failed in $dir" } }
function Head([string]$dir) { (& git -C $dir rev-parse HEAD).Trim() }
function Run([string]$dir, [string]$script, [string[]]$extra) {
  Push-Location $dir
  try { $out = & pwsh -NoProfile -File $script @extra 2>&1; $code = $LASTEXITCODE } finally { Pop-Location }
  return @{ Code = $code; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
}
# Runs check-forbidden -PrePush with pre-push style ref lines on stdin, like git does.
function RunPrePush([string]$dir, [string]$exe, [string]$stdin) {
  Push-Location $dir
  try { $out = $stdin | & $exe -NoProfile -ExecutionPolicy Bypass -File $CF -PrePush 2>&1; $code = $LASTEXITCODE } finally { Pop-Location }
  return @{ Code = $code; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
}
function Check([string]$name, $r, [int]$code, [string]$pattern) {
  $ok = ($r.Code -eq $code) -and ($r.Out -match $pattern)
  $script:results += [pscustomobject]@{ Test = $name; Pass = $ok; Exit = $r.Code; Out = (($r.Out -split "`n") | Where-Object { $_.Trim() } | Select-Object -Last 1) }
}
function Assert([string]$name, [bool]$ok, [string]$info) { $script:results += [pscustomobject]@{ Test = $name; Pass = $ok; Exit = ''; Out = $info } }

function New-MiniPdf([string]$path, [string]$text) {
  $objs = @(
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 144] /Contents 4 0 R /Resources << /Font << /F1 5 0 R >> >> >>',
    $null,
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>'
  )
  $stream = "BT /F1 12 Tf 20 100 Td ($text) Tj ET"
  $objs[3] = "<< /Length $($stream.Length) >>`nstream`n$stream`nendstream"
  $sb = [Text.StringBuilder]::new("%PDF-1.4`n")
  $offsets = @()
  for ($i = 0; $i -lt $objs.Count; $i++) { $offsets += $sb.Length; [void]$sb.Append("$($i + 1) 0 obj`n$($objs[$i])`nendobj`n") }
  $xref = $sb.Length
  [void]$sb.Append("xref`n0 $($objs.Count + 1)`n0000000000 65535 f `n")
  foreach ($o in $offsets) { [void]$sb.Append(("{0:D10} 00000 n `n" -f $o)) }
  [void]$sb.Append("trailer << /Size $($objs.Count + 1) /Root 1 0 R >>`nstartxref`n$xref`n%%EOF`n")
  [IO.File]::WriteAllText($path, $sb.ToString(), [Text.Encoding]::ASCII)
}

try {
  # Fake "main checkout" with tools/ + worktrees
  $M = Join-Path $T 'main'
  New-Item -ItemType Directory $M, (Join-Path $M 'tools') | Out-Null
  G $M init -b base; G $M config user.name test; G $M config user.email test@example.invalid
  Copy-Item $CF (Join-Path $M 'tools/check-forbidden.ps1')
  Set-Content (Join-Path $M 'README.md') 'x' -NoNewline
  G $M add -A; G $M commit -m init
  $F = Join-Path $M '.worktrees/feat'; $OM = Join-Path $M '.worktrees/onmain'
  G $M worktree add $F -b feat
  G $M worktree add $OM -b main
  $Hd = Join-Path $M 'handoff'; New-Item -ItemType Directory $Hd | Out-Null; G $Hd init -b main
  $Other = Join-Path $T 'other'; New-Item -ItemType Directory $Other | Out-Null; G $Other init -b feat

  # checkpoint refusals
  Check 'checkpoint refuses main checkout' (Run $M $CP @('-Main', $M)) 1 'REFUSED'
  Check 'checkpoint refuses handoff dir' (Run $Hd $CP @('-Main', $M)) 1 'REFUSED'
  Check 'checkpoint refuses repo outside .worktrees' (Run $Other $CP @('-Main', $M)) 1 'REFUSED'
  Check 'checkpoint refuses branch main' (Run $OM $CP @('-Main', $M)) 1 "default branch 'main'"
  Check 'checkpoint refuses real C:/NDH/Portfolio' (Run 'C:/NDH/Portfolio' $CP @()) 1 'REFUSED'

  # forbidden term -> nothing committed, staged changes left
  $h0 = Head $F
  Set-Content (Join-Path $F 'leak.md') "hello $Term" -NoNewline
  Check 'checkpoint blocks forbidden term' (Run $F $CP @('-Main', $M)) 1 'NOT committed: forbidden'
  Assert 'no commit after forbidden term' ((Head $F) -eq $h0) 'HEAD unchanged'
  $st = (& git -C $F diff --cached --name-only) -join ','
  Assert 'staged changes left as they are' ($st -match 'leak.md') "staged=$st"
  G $F reset -q; Remove-Item (Join-Path $F 'leak.md')

  # commit ok, no remote -> exit 2 "committed locally"
  Set-Content (Join-Path $F 'ok.md') 'fine' -NoNewline
  Check 'checkpoint commits, push fails (no remote)' (Run $F $CP @('-Main', $M)) 2 'committed locally, push failed'
  Assert 'HEAD advanced' ((Head $F) -ne $h0) 'new commit'
  Check 'nothing new -> not "committed"' (Run $F $CP @('-Main', $M)) 2 'nothing new; push failed'

  # with remote -> pushed
  $B = Join-Path $T 'remote.git'; & git init --bare -b base $B 2>&1 | Out-Null
  G $F remote add origin $B
  Check 'checkpoint pushes with remote' (Run $F $CP @('-Main', $M)) 0 'checkpoint pushed: feat'

  # check-forbidden: staged PDF containing a term must be caught (temp-name bug regression)
  New-MiniPdf (Join-Path $F 'doc.pdf') $Term
  G $F add doc.pdf
  Check 'check-forbidden -Staged catches term inside PDF' (Run $F $CF @('-Staged')) 1 'HIT doc.pdf page 1'
  G $F reset -q; Remove-Item (Join-Path $F 'doc.pdf')
  New-MiniPdf (Join-Path $F 'clean.pdf') 'nothing here'
  G $F add clean.pdf
  Check 'check-forbidden -Staged clean PDF passes' (Run $F $CF @('-Staged')) 0 'clean'
  G $F reset -q
  # CI mode never prints the term
  Set-Content (Join-Path $F 'ci.md') "x $Term" -NoNewline
  $r = Run $F $CF @('-Path', '.', '-Ci')
  Check 'check-forbidden -Ci reports hit' $r 1 'HIT ci.md line 1 term#0'
  Assert 'check-forbidden -Ci does not print term' (-not ($r.Out -match [regex]::Escape($Term))) 'term absent from output'
  Remove-Item (Join-Path $F 'ci.md')
  # Nested folder named like a root skip dir must still be scanned (x/handoff/, x/vendor/)
  New-Item -ItemType Directory (Join-Path $F 'x/handoff'), (Join-Path $F 'x/vendor') -Force | Out-Null
  Set-Content (Join-Path $F 'x/handoff/SKILL.md') "x $Term" -NoNewline
  Check 'nested x/handoff/ is scanned' (Run $F $CF @('-Path', '.', '-Ci')) 1 'HIT x/handoff/SKILL.md line 1'
  Remove-Item (Join-Path $F 'x/handoff/SKILL.md')
  Set-Content (Join-Path $F 'x/vendor/lib.js') "x $Term" -NoNewline
  Check 'nested x/vendor/ is scanned' (Run $F $CF @('-Path', '.', '-Ci')) 1 'HIT x/vendor/lib.js line 1'
  Remove-Item (Join-Path $F 'x') -Recurse -Force
  # Root-level skip dir is still skipped
  New-Item -ItemType Directory (Join-Path $F 'handoff') -Force | Out-Null
  Set-Content (Join-Path $F 'handoff/private.md') "x $Term" -NoNewline
  Check 'root handoff/ is skipped' (Run $F $CF @('-Path', '.', '-Ci')) 0 'clean'
  Remove-Item (Join-Path $F 'handoff') -Recurse -Force
  # -PrePush (regression: git's -p flag was parsed as a PowerShell parameter)
  $Z = '0000000000000000000000000000000000000000'
  $pushed = Head $F
  Set-Content (Join-Path $F 'pp.md') 'clean line' -NoNewline
  G $F add pp.md; G $F commit -q -m 'clean change'
  $s1 = "refs/heads/feat $(Head $F) refs/heads/feat $pushed`n"
  Check 'pre-push clean range (pwsh)' (RunPrePush $F 'pwsh' $s1) 0 'clean'
  Check 'pre-push clean range (powershell 5.1)' (RunPrePush $F 'powershell' $s1) 0 'clean'
  Check 'pre-push new branch, clean' (RunPrePush $F 'pwsh' "refs/heads/feat $(Head $F) refs/heads/feat $Z`n") 0 'clean'
  Set-Content (Join-Path $F 'pp.md') "added $Term" -NoNewline
  G $F add pp.md; G $F commit -q -m 'leak in diff'
  $r = RunPrePush $F 'pwsh' "refs/heads/feat $(Head $F) refs/heads/feat $pushed`n"
  Check 'pre-push catches term in added line' $r 1 'HIT outgoing-diff'
  Check 'pre-push catches term in added line (5.1)' (RunPrePush $F 'powershell' "refs/heads/feat $(Head $F) refs/heads/feat $pushed`n") 1 'HIT outgoing-diff'
  G $F reset -q --hard $pushed
  Set-Content (Join-Path $F 'pp2.md') 'ok' -NoNewline
  G $F add pp2.md; G $F commit -q -m "msg $Term"
  Check 'pre-push catches term in commit message' (RunPrePush $F 'pwsh' "refs/heads/feat $(Head $F) refs/heads/feat $pushed`n") 1 'HIT commit-messages'
  Check 'pre-push unknown remote sha fails closed' (RunPrePush $F 'pwsh' "refs/heads/feat $(Head $F) refs/heads/feat 1111111111111111111111111111111111111111`n") 1 'git fetch'
  G $F reset -q --hard $pushed
  # Missing terms file fails closed
  $env:FORBIDDEN_TERMS_FILE = Join-Path $T 'missing.txt'
  Check 'missing terms file fails closed' (Run $F $CF @('-Path', '.')) 1 'terms file not found'
  $env:FORBIDDEN_TERMS_FILE = $Terms
}
finally {
  Get-ChildItem $T -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object { try { $_.Attributes = 'Normal' } catch {} }
  Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue
}

$results | Format-Table -AutoSize | Out-String -Width 220 | Write-Output
$failed = @($results | Where-Object { -not $_.Pass }).Count
Write-Output ("{0} tests, {1} failed" -f $results.Count, $failed)
exit ([int]($failed -gt 0))
