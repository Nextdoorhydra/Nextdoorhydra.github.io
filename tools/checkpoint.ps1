#Requires -Version 7.2
<#
  checkpoint.ps1 - commit + push all work-in-progress of the CURRENT task worktree.
  ASCII only. Spec: handoff/PLAN.md section 9. Tests: tools/tests/test-checkpoint.ps1
  Run inside C:/NDH/Portfolio/.worktrees/<lane>-<desc>:
    pwsh -NoProfile -File tools/checkpoint.ps1
  Exit: 0 "checkpoint pushed: ..."
        1 "checkpoint REFUSED/NOT committed/FAILED: ..."
        2 "checkpoint committed locally, push failed: ..." | "checkpoint: nothing new; push failed: ..."
  Afterwards ALWAYS run handoff/bin/save-context.ps1 (even when this fails).
#>
param(
  [int]$NetTimeoutSec = 120,
  [string]$Main = 'C:/NDH/Portfolio'   # main checkout root (parameter only for tests)
)
$ErrorActionPreference = 'Stop'
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'

function Say([string]$m) { [Console]::Out.WriteLine($m) }
function Norm([string]$p) { return ([IO.Path]::GetFullPath($p) -replace '\\', '/').TrimEnd('/').ToLowerInvariant() }
function Invoke-G([string[]]$a) {
  $ErrorActionPreference = 'Continue'
  $o = & git @a 2>&1
  return [pscustomobject]@{ Code = $LASTEXITCODE; Out = (($o | ForEach-Object { "$_" }) -join "`n") }
}

try {
  $top = Invoke-G @('rev-parse', '--show-toplevel')
  if ($top.Code -ne 0) { Say 'checkpoint REFUSED: not inside a git worktree'; exit 1 }
  $topPath = $top.Out.Trim()
  $topN = Norm $topPath
  $wtRoot = (Norm "$Main/.worktrees") + '/'
  if ($topN -eq (Norm $Main) -or $topN -eq (Norm "$Main/handoff") -or -not $topN.StartsWith($wtRoot)) {
    Say "checkpoint REFUSED: run it inside $Main/.worktrees/<lane>-<desc> (current: $topPath)"; exit 1
  }
  Set-Location $topPath

  $br = Invoke-G @('symbolic-ref', '-q', '--short', 'HEAD')
  if ($br.Code -ne 0) { Say 'checkpoint REFUSED: detached HEAD'; exit 1 }
  $branch = $br.Out.Trim()
  $def = Invoke-G @('symbolic-ref', '--short', 'refs/remotes/origin/HEAD')
  $default = if ($def.Code -eq 0) { $def.Out.Trim() -replace '^origin/', '' } else { 'main' }
  if ($branch -eq $default -or $branch -eq 'main') { Say "checkpoint REFUSED: on default branch '$branch'"; exit 1 }

  $add = Invoke-G @('add', '-A', '--', '.')
  if ($add.Code -ne 0) { Say "checkpoint FAILED: git add: $($add.Out)"; exit 1 }
  $staged = Invoke-G @('diff', '--cached', '--name-only')
  if ($staged.Out.Trim()) { Say 'staged:'; $staged.Out -split "`n" | ForEach-Object { Say "  $_" } }

  $committed = $false
  $q = Invoke-G @('diff', '--cached', '--quiet')
  if ($q.Code -eq 1) {
    # The pre-commit hook also runs this; run it explicitly for a clear message.
    & pwsh -NoProfile -File (Join-Path $topPath 'tools/check-forbidden.ps1') -Staged
    if ($LASTEXITCODE -ne 0) { Say 'checkpoint NOT committed: forbidden-terms check failed (staged changes left as they are)'; exit 1 }
    $c = Invoke-G @('commit', '-m', 'wip: checkpoint')
    if ($c.Code -ne 0) { Say "checkpoint NOT committed: $($c.Out -split "`n" | Select-Object -Last 1)"; exit 1 }
    $committed = $true
  } elseif ($q.Code -ne 0) { Say 'checkpoint FAILED: git diff --cached'; exit 1 }
  $prefix = if ($committed) { 'checkpoint committed locally, push failed' } else { 'checkpoint: nothing new; push failed' }

  $psi = [Diagnostics.ProcessStartInfo]::new('git')
  foreach ($a in @('push', '-u', 'origin', $branch)) { $psi.ArgumentList.Add($a) }
  $psi.WorkingDirectory = $topPath
  $psi.RedirectStandardError = $true; $psi.RedirectStandardOutput = $true; $psi.UseShellExecute = $false
  $p = [Diagnostics.Process]::Start($psi)
  $errT = $p.StandardError.ReadToEndAsync(); $null = $p.StandardOutput.ReadToEndAsync()
  if (-not $p.WaitForExit($NetTimeoutSec * 1000)) {
    try { $p.Kill($true) } catch { }
    Say "${prefix}: timeout (branch $branch)"; exit 2
  }
  if ($p.ExitCode -ne 0) {
    $first = ($errT.Result -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
    Say "${prefix}: $first (branch $branch)"; exit 2
  }
  Say "checkpoint pushed: $branch @ $((Invoke-G @('rev-parse', '--short', 'HEAD')).Out.Trim())"
  exit 0
} catch {
  Say "checkpoint FAILED: $($_.Exception.Message)"; exit 1
}
