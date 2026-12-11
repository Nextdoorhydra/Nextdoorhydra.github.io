#Requires -Version 7.0
<#
  checkpoint.ps1 - commit + push all work-in-progress of the CURRENT task worktree.
  ASCII only. Spec: handoff/PLAN.md section 9.
  Run inside C:/NDH/Portfolio/.worktrees/<lane>-<desc>:
    pwsh -NoProfile -File tools/checkpoint.ps1
  Exit: 0 ok ("checkpoint pushed" / "checkpoint: nothing new, pushed"),
        1 refused / not committed, 2 committed locally but push failed.
  Afterwards ALWAYS run handoff/bin/save-context.ps1 (even when this fails).
#>
param([int]$NetTimeoutSec = 120)
$ErrorActionPreference = 'Stop'
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'
$Main = 'C:/NDH/Portfolio'

function Say([string]$m) { [Console]::Out.WriteLine($m) }
function Norm([string]$p) { return ([IO.Path]::GetFullPath($p) -replace '\\', '/').TrimEnd('/').ToLowerInvariant() }
function Git([string[]]$a) {
  $o = & git @a 2>&1
  return [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($o -join "`n") }
}

try {
  $top = Git @('rev-parse', '--show-toplevel')
  if ($top.Code -ne 0) { Say 'checkpoint REFUSED: not inside a git worktree'; exit 1 }
  $topN = Norm $top.Out.Trim()
  $wtRoot = (Norm "$Main/.worktrees") + '/'
  if ($topN -eq (Norm $Main) -or $topN -eq (Norm "$Main/handoff") -or -not $topN.StartsWith($wtRoot)) {
    Say "checkpoint REFUSED: run it inside $Main/.worktrees/<lane>-<desc> (current: $($top.Out.Trim()))"; exit 1
  }
  Set-Location $top.Out.Trim()

  $br = Git @('symbolic-ref', '-q', '--short', 'HEAD')
  if ($br.Code -ne 0) { Say 'checkpoint REFUSED: detached HEAD'; exit 1 }
  $branch = $br.Out.Trim()
  $def = Git @('symbolic-ref', '--short', 'refs/remotes/origin/HEAD')
  $default = if ($def.Code -eq 0) { $def.Out.Trim() -replace '^origin/', '' } else { 'main' }
  if ($branch -eq $default -or $branch -eq 'main') { Say "checkpoint REFUSED: on default branch '$branch'"; exit 1 }

  $add = Git @('add', '-A', '--', '.')
  if ($add.Code -ne 0) { Say "checkpoint FAILED: git add: $($add.Out)"; exit 1 }
  $staged = Git @('diff', '--cached', '--name-only')
  if ($staged.Out.Trim()) { Say "staged:"; $staged.Out -split "`n" | ForEach-Object { Say "  $_" } }

  $q = Git @('diff', '--cached', '--quiet')
  if ($q.Code -eq 1) {
    # pre-commit hook runs check-forbidden -Staged; run it explicitly too for a clear message
    & pwsh -NoProfile -File (Join-Path $top.Out.Trim() 'tools/check-forbidden.ps1') -Staged
    if ($LASTEXITCODE -ne 0) { Say 'checkpoint NOT committed: forbidden-terms check failed (staged changes left as they are)'; exit 1 }
    $c = Git @('commit', '-m', 'wip: checkpoint')
    if ($c.Code -ne 0) { Say "checkpoint NOT committed: $($c.Out -split "`n" | Select-Object -Last 1)"; exit 1 }
  } elseif ($q.Code -ne 0) { Say 'checkpoint FAILED: git diff --cached'; exit 1 }

  $psi = [Diagnostics.ProcessStartInfo]::new('git')
  foreach ($a in @('push', '-u', 'origin', $branch)) { $psi.ArgumentList.Add($a) }
  $psi.RedirectStandardError = $true; $psi.RedirectStandardOutput = $true; $psi.UseShellExecute = $false
  $p = [Diagnostics.Process]::Start($psi)
  $errT = $p.StandardError.ReadToEndAsync(); $null = $p.StandardOutput.ReadToEndAsync()
  if (-not $p.WaitForExit($NetTimeoutSec * 1000)) {
    try { $p.Kill($true) } catch { }
    Say "checkpoint committed locally, push failed: timeout (branch $branch)"; exit 2
  }
  if ($p.ExitCode -ne 0) {
    $first = ($errT.Result -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 1)
    Say "checkpoint committed locally, push failed: $first (branch $branch)"; exit 2
  }
  Say "checkpoint pushed: $branch @ $((Git @('rev-parse', '--short', 'HEAD')).Out.Trim())"
  exit 0
} catch {
  Say "checkpoint FAILED: $($_.Exception.Message)"; exit 1
}
