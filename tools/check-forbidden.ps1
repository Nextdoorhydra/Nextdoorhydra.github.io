<#
  check-forbidden.ps1 - keeps forbidden terms out of the public repo.
  ASCII only (Windows PowerShell 5.1 fallback must parse it). Works on pwsh 7 too.

  Modes (pick one):
    -Staged          scan staged content + staged paths (pre-commit hook)
    -PrePush         scan outgoing commits (added lines + messages + ref names);
                     reads pre-push ref lines from stdin
    -Path <p,...>    scan files / directories on disk (CI, manual)

  Options:
    -Ci              print only location + term index, never the term or the text
    -TermsFile <f>   default: $env:FORBIDDEN_TERMS_FILE, else
                     <main checkout>/handoff/private/forbidden-terms.txt

  Exit 0 = clean. Exit 1 = hit found OR any error (fails closed).
#>
param(
  [switch]$Staged,
  [switch]$PrePush,
  [string[]]$Path,
  [switch]$Ci,
  [string]$TermsFile
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
$script:Utf8 = New-Object System.Text.UTF8Encoding($false)
$script:Hits = 0
$script:Terms = @()
$script:SkipDirs = @('.git', 'node_modules', 'vendor', '.jekyll-cache', '.sass-cache', 'handoff', '.worktrees', '.bundle')

function Say([string]$msg) { [Console]::Out.WriteLine($msg) }

# Takes ONE array argument (call as: Invoke-Git @('log', '-p')). Not an advanced function and
# no ValueFromRemainingArguments: otherwise PowerShell parses git flags such as -p as its own
# parameters ("-p is ambiguous: -ProgressAction, -PipelineVariable").
function Invoke-Git([string[]]$GitArgs) {
  $out = & git @GitArgs 2>$null
  if ($LASTEXITCODE -ne 0) { throw ("git " + ($GitArgs -join ' ') + " failed (exit $LASTEXITCODE)") }
  return $out
}

function Get-DefaultTermsFile {
  if ($env:FORBIDDEN_TERMS_FILE) { return $env:FORBIDDEN_TERMS_FILE }
  $common = Invoke-Git @('rev-parse', '--path-format=absolute', '--git-common-dir')
  $main = Split-Path -Parent ([string]$common).Trim()
  return (Join-Path $main 'handoff/private/forbidden-terms.txt')
}

function Read-Terms([string]$file) {
  if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
    throw "terms file not found: $file (see handoff/private/README.md)"
  }
  $raw = [IO.File]::ReadAllText($file, $script:Utf8)
  $raw = $raw.TrimStart([char]0xFEFF)
  $list = New-Object System.Collections.Generic.List[string]
  foreach ($l in ($raw -split "`n")) {
    $t = $l.Trim([char[]]@("`r", ' ', "`t"))
    if ($t.Length -eq 0 -or $t.StartsWith('#')) { continue }
    $list.Add($t)
  }
  if ($list.Count -eq 0) { throw "terms file has zero terms: $file" }
  return , $list.ToArray()
}

function Find-TermIndex([string]$text) {
  $found = @()
  for ($k = 0; $k -lt $script:Terms.Count; $k++) {
    if ($text.IndexOf($script:Terms[$k], [StringComparison]::OrdinalIgnoreCase) -ge 0) { $found += $k }
  }
  return , $found
}

function Format-Label([string]$label) {
  if ($Ci -and (Find-TermIndex $label).Count -gt 0) { return '<path redacted>' }
  return $label
}

function Report([string]$label, [string]$where, [int]$k) {
  $script:Hits++
  $l = Format-Label $label
  if ($Ci) { Say ("HIT {0} {1} term#{2}" -f $l, $where, $k) }
  else { Say ("HIT {0} {1} term#{2} '{3}'" -f $l, $where, $k, $script:Terms[$k]) }
}

function Test-Text([string]$label, [string]$text) {
  $lines = $text -split "`n"
  for ($i = 0; $i -lt $lines.Count; $i++) {
    foreach ($k in (Find-TermIndex $lines[$i])) { Report $label ("line " + ($i + 1)) $k }
  }
}

function Test-Pdf([string]$label, [string]$file) {
  if (-not (Get-Command pdftotext -ErrorAction SilentlyContinue)) {
    throw "pdftotext is required to scan PDF: $(Format-Label $label)"
  }
  $txt = & pdftotext -q -enc UTF-8 $file - 2>$null
  if ($LASTEXITCODE -ne 0) { throw "pdftotext failed on $(Format-Label $label)" }
  $pages = (($txt -join "`n") -split "`f")
  for ($p = 0; $p -lt $pages.Count; $p++) {
    foreach ($k in (Find-TermIndex $pages[$p])) { Report $label ("page " + ($p + 1)) $k }
  }
}

function Test-File([string]$label, [string]$file) {
  foreach ($k in (Find-TermIndex $label)) { Report $label 'path' $k }
  # Decide by the logical path ($label): in -Staged mode $file is a temp name without extension.
  if ($label.ToLowerInvariant().EndsWith('.pdf')) { Test-Pdf $label $file; return }
  $bytes = [IO.File]::ReadAllBytes($file)
  $n = [Math]::Min($bytes.Length, 8000)
  for ($i = 0; $i -lt $n; $i++) { if ($bytes[$i] -eq 0) { return } }  # binary (images etc.): not scannable
  Test-Text $label ($script:Utf8.GetString($bytes))
}

function Invoke-Staged {
  $top = ([string](Invoke-Git @('rev-parse', '--show-toplevel'))).Trim()
  Push-Location $top
  try {
    $raw = (& git diff --cached --name-only --diff-filter=ACMR -z) -join ''
    if ($LASTEXITCODE -ne 0) { throw 'git diff --cached failed' }
    $files = $raw -split "`0" | Where-Object { $_ -ne '' }
    foreach ($f in $files) {
      $line = ([string](Invoke-Git @('checkout-index', '--temp', '--', $f))).Trim()
      $tmp = ($line -split "`t")[0]
      try { Test-File $f (Join-Path $top $tmp) }
      finally { Remove-Item -LiteralPath (Join-Path $top $tmp) -Force -ErrorAction SilentlyContinue }
    }
  } finally { Pop-Location }
}

function Invoke-PrePush {
  $stdin = [Console]::In.ReadToEnd()
  foreach ($row in ($stdin -split "`n")) {
    $parts = $row.Trim() -split '\s+'
    if ($parts.Count -lt 4) { continue }
    $localRef = $parts[0]; $localSha = $parts[1]; $remoteRef = $parts[2]; $remoteSha = $parts[3]
    if ($localSha -match '^0+$') { continue }   # branch delete
    foreach ($k in (Find-TermIndex $localRef)) { Report 'ref' 'local-ref' $k }
    foreach ($k in (Find-TermIndex $remoteRef)) { Report 'ref' 'remote-ref' $k }
    if ($remoteSha -match '^0+$') {
      $range = @($localSha, '--not', '--remotes')
    } else {
      & git cat-file -e "$remoteSha^{commit}" 2>$null
      if ($LASTEXITCODE -ne 0) { throw "remote commit $remoteSha is not present locally: run 'git fetch' first" }
      $range = @("$remoteSha..$localSha")
    }
    $msgs = Invoke-Git (@('log', '--format=%B') + $range)
    Test-Text "commit-messages($localRef)" (($msgs) -join "`n")
    $diff = Invoke-Git (@('log', '-p', '--no-color', '--no-ext-diff', '--format=') + $range)
    $added = @($diff | Where-Object { $_.StartsWith('+') -and -not $_.StartsWith('+++') })
    Test-Text "outgoing-diff($localRef)" ($added -join "`n")
    # Note: binary blobs (PDF) in history are not scanned here; pre-commit + CI cover them.
  }
}

function Invoke-Paths([string[]]$roots) {
  foreach ($r in $roots) {
    $full = (Resolve-Path -LiteralPath $r).Path
    if (Test-Path -LiteralPath $full -PathType Leaf) { Test-File $r $full; continue }
    $base = $full.TrimEnd('\', '/')
    Get-ChildItem -LiteralPath $full -Recurse -File -Force | ForEach-Object {
      $rel = $_.FullName.Substring($base.Length).TrimStart('\', '/')
      $segs = $rel -split '[\\/]'
      $skip = $false
      # Skip dirs apply only at the top level of the scanned root (e.g. ./handoff, ./vendor),
      # never to nested folders that happen to share a name (e.g. .claude/skills/handoff).
      if ($segs.Count -gt 1 -and $script:SkipDirs -contains $segs[0]) { $skip = $true }
      # .git internals are skipped at any depth.
      if ($segs.Count -gt 1) { foreach ($s in $segs[0..($segs.Count - 2)]) { if ($s -eq '.git') { $skip = $true } } }
      if (-not $skip) { Test-File ($rel -replace '\\', '/') $_.FullName }
    }
  }
}

try {
  $modes = @(@($Staged.IsPresent, $PrePush.IsPresent, [bool]$Path) | Where-Object { $_ })
  if ($modes.Count -ne 1) { throw 'choose exactly one mode: -Staged, -PrePush or -Path' }
  if (-not $TermsFile) { $TermsFile = Get-DefaultTermsFile }
  $script:Terms = Read-Terms $TermsFile

  if ($Staged) { Invoke-Staged }
  elseif ($PrePush) { Invoke-PrePush }
  else { Invoke-Paths $Path }

  if ($script:Hits -gt 0) {
    Say ("check-forbidden: FORBIDDEN TERMS FOUND ({0} hit(s)). Nothing may be committed/pushed until removed." -f $script:Hits)
    exit 1
  }
  Say ("check-forbidden: clean ({0} terms checked)" -f $script:Terms.Count)
  exit 0
} catch {
  Say ("check-forbidden: ERROR: " + $_.Exception.Message)
  exit 1
}
