# abbestack cross-CLI dispatch (PowerShell).
# Dot-sourced by tests with -DotSourceOnly; run directly for dispatch.
#
# Envelope parsing contract: header fields are read only from lines before
# the `--- <body_delimiter> ---` delimiter. Never scan the whole blob — a
# body (reviewed source, echoed prompt) can contain forged `status:` /
# `cross_model:` lines. Consumers must use Get-PanelHeader, not Select-String
# / grep over the whole envelope. Required call: Get-PanelHeader -Field <name>
# -Path <envelope-file>. Positional text form (envelope, field) is also accepted.

param(
  [Parameter(Position = 0)] [string] $Family,
  [Parameter(Position = 1)] [string] $PromptFile,
  [switch] $DotSourceOnly
)

# Output patterns are checked BEFORE the exit code, deliberately. A CLI may
# print a quota error and still exit 0, and misreading that as success would
# silently label a failed review as a cross-model one.
#
# The scan stops at a bound for exit-0 output. A quota or auth wall is a short
# message; a long answer on a clean exit is a real review, and a review can
# discuss rate limits. Past the bound, exit 0 means ok. A non-zero exit is
# always scanned in full.
$ClassifyScanBound = 2000

function Classify-Output([int] $Code, [string] $Out) {
  if ($Code -eq 0 -and ([string]$Out).Length -gt $ClassifyScanBound) { return 'ok' }
  $lower = ([string]$Out).ToLowerInvariant()

  foreach ($p in @(
      'usage limit',
      'rate limit',
      'quota exceeded',
      'exceeded your quota',
      'out of credits',
      'insufficient credits',
      'too many requests',
      'error 429',
      'http 429'
    )) {
    if ($lower.Contains($p)) { return 'quota' }
  }
  foreach ($p in @(
      'not logged in',
      'please run /login',
      'not authenticated',
      'unauthorized',
      'invalid api key',
      'please log in'
    )) {
    if ($lower.Contains($p)) { return 'unauthenticated' }
  }
  if ($Code -ne 0) { return 'error' }
  return 'ok'
}

# Models and effort follow the review role in
# skills/orchestrate/references/model-roster.md; change both together.
function Get-FamilyCommand([string] $F) {
  switch ($F) {
    'claude' {
      [pscustomobject]@{
        Bin     = 'claude'
        Args    = @('-p', '--model', 'claude-opus-5-5', '--effort', 'high')
        Display = 'claude -p --model claude-opus-5-5 --effort high'
      }
    }
    'codex' {
      [pscustomobject]@{
        Bin     = 'codex'
        Args    = @('exec', '--skip-git-repo-check', '-m', 'gpt-6.1-sol', '-c', 'model_reasoning_effort=high')
        Display = 'codex exec --skip-git-repo-check -m gpt-6.1-sol -c model_reasoning_effort=high'
      }
    }
    default { $null }
  }
}

function Emit($Family, $Command, $Status, $CrossModel, $Body) {
  # $RANDOM in bash is 0-32767; Get-Random -Maximum is exclusive of the bound.
  $delim = '{0:x4}{1:x4}{2:x4}{3:x4}' -f `
    (Get-Random -Maximum 32768), (Get-Random -Maximum 32768),
    (Get-Random -Maximum 32768), (Get-Random -Maximum 32768)
  $lines = [System.Collections.Generic.List[string]]::new()
  [void]$lines.Add('=== abbestack panel ===')
  [void]$lines.Add("family: $Family")
  [void]$lines.Add("command: $Command")
  [void]$lines.Add("status: $Status")
  [void]$lines.Add("cross_model: $CrossModel")
  if ($CrossModel -ne 'yes') {
    [void]$lines.Add('note: NOT a cross-model review. Do not present it as one.')
  }
  [void]$lines.Add("body_delimiter: $delim")
  [void]$lines.Add("--- $delim ---")
  $bodyText = ([string]$Body).Replace("`r`n", "`n").Replace("`r", "`n").TrimEnd("`n")
  Write-Output (($lines -join "`n") + "`n" + $bodyText + "`n")
}

function Get-PanelLines([string] $EnvelopeText) {
  $normalized = ([string]$EnvelopeText) -replace "`r`n", "`n" -replace "`r", "`n"
  $lines = [System.Collections.Generic.List[string]]::new()
  $reader = New-Object System.IO.StringReader($normalized)
  try {
    while ($null -ne ($line = $reader.ReadLine())) {
      [void]$lines.Add($line)
    }
  } finally {
    $reader.Dispose()
  }
  # Always a List so a 1-line envelope is not unwrapped to a string of chars.
  return $lines
}

function Resolve-PanelEnvelope([string] $EnvelopeText, [string] $Path) {
  if (-not [string]::IsNullOrEmpty($Path)) {
    return [System.IO.File]::ReadAllText($Path)
  }
  if (-not [string]::IsNullOrEmpty($EnvelopeText) -and
      ($EnvelopeText.IndexOfAny([char[]]@([char]10, [char]13)) -lt 0) -and
      (Test-Path -LiteralPath $EnvelopeText -PathType Leaf)) {
    return [System.IO.File]::ReadAllText($EnvelopeText)
  }
  return [string]$EnvelopeText
}

# Get-PanelHeader <EnvelopeText> <FieldName>
# Get-PanelHeader -Field <name> -Path <envelope-file>
# Returns the named header field's value from the header region ONLY.
# Stops at the `--- <body_delimiter> ---` line. A field that appears only
# in the body returns empty, not the body value.
function Get-PanelHeader {
  param(
    [Parameter(Position = 0)] [string] $EnvelopeText,
    [Parameter(Position = 1)] [string] $FieldName,
    [string] $Field,
    [string] $Path
  )
  $text = Resolve-PanelEnvelope $EnvelopeText $Path
  $name = if (-not [string]::IsNullOrEmpty($Field)) { $Field } else { $FieldName }
  $prefix = "${name}: "
  $delim = $null
  foreach ($line in @(Get-PanelLines $text)) {
    if ($null -ne $delim -and $line -eq "--- $delim ---") { break }
    if ($null -eq $delim -and $line.StartsWith('body_delimiter: ', [StringComparison]::Ordinal)) {
      $delim = $line.Substring('body_delimiter: '.Length)
    }
    if ($line.StartsWith($prefix, [StringComparison]::Ordinal)) {
      return $line.Substring($prefix.Length)
    }
  }
  return [string]::Empty
}

# Get-PanelBody <EnvelopeText>
# Get-PanelBody -Path <envelope-file>
# Body only, after the delimiter line.
function Get-PanelBody {
  param(
    [Parameter(Position = 0)] [string] $EnvelopeText,
    [string] $Path
  )
  $text = Resolve-PanelEnvelope $EnvelopeText $Path
  $delim = $null
  $found = $false
  $body = [System.Collections.Generic.List[string]]::new()
  foreach ($line in @(Get-PanelLines $text)) {
    if (-not $found) {
      if ($null -eq $delim -and $line.StartsWith('body_delimiter: ', [StringComparison]::Ordinal)) {
        $delim = $line.Substring('body_delimiter: '.Length)
        continue
      }
      if ($null -ne $delim -and $line -eq "--- $delim ---") {
        $found = $true
      }
      continue
    }
    [void]$body.Add($line)
  }
  return ($body -join "`n")
}

function Get-FamilyBinary([string] $Bin) {
  # TotalCount 1: Get-Command otherwise returns every PATH match, and
  # .Source on that collection concatenates the paths.
  Get-Command $Bin -CommandType Application -TotalCount 1 -ErrorAction SilentlyContinue
}

function Invoke-FamilyCli([string] $Bin, [string[]] $CliArgs) {
  $cmdInfo = Get-FamilyBinary $Bin
  $resolved = $cmdInfo.Source
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.UseShellExecute = $false
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.CreateNoWindow = $true
  $psi.WorkingDirectory = (Get-Location).Path

  $ext = [System.IO.Path]::GetExtension($resolved)
  if ($ext -eq '.cmd' -or $ext -eq '.bat') {
    # /S: strip the outer quotes around the command string so interior
    # quoted paths and args survive cmd's /C quote-eating rule.
    $psi.FileName = $env:ComSpec
    $quoted = @($resolved) + @($CliArgs) | ForEach-Object {
      '"' + ($_ -replace '"', '""') + '"'
    }
    $psi.Arguments = '/d /s /c "' + ($quoted -join ' ') + '"'
  } else {
    $psi.FileName = $resolved
    foreach ($a in $CliArgs) {
      [void]$psi.ArgumentList.Add([string]$a)
    }
  }

  $p = New-Object System.Diagnostics.Process
  $p.StartInfo = $psi
  [void]$p.Start()
  # Closed stdin is the PowerShell equivalent of bash `< /dev/null`.
  $p.StandardInput.Close()
  $stdoutTask = $p.StandardOutput.ReadToEndAsync()
  $stderrTask = $p.StandardError.ReadToEndAsync()
  $p.WaitForExit()
  $combined = $stdoutTask.GetAwaiter().GetResult() + $stderrTask.GetAwaiter().GetResult()
  $combined = $combined.Replace("`r`n", "`n").Replace("`r", "`n").TrimEnd("`n")
  return @{ Code = $p.ExitCode; Out = $combined }
}

function Invoke-Panel([string] $Family, [string] $PromptFile) {
  $script:LAST_PANEL_OK = $false
  $spec = Get-FamilyCommand $Family
  if (-not $spec) {
    Emit $Family 'unknown' 'error' 'no' "Unknown family: $Family"
    return
  }

  $bin = $spec.Bin
  $display = $spec.Display
  if (-not (Get-FamilyBinary $bin)) {
    Emit $Family $display 'missing' 'no' "$bin is not installed or not on PATH."
    return
  }

  # -PathType Leaf is the -f check: a directory is readable but not a prompt file.
  if (-not (Test-Path -LiteralPath $PromptFile -PathType Leaf)) {
    Emit $Family $display 'error' 'no' "Prompt file not readable: $PromptFile"
    return
  }
  try {
    $prompt = [System.IO.File]::ReadAllText($PromptFile)
  } catch {
    Emit $Family $display 'error' 'no' "Prompt file not readable: $PromptFile"
    return
  }
  if ($null -eq $prompt) { $prompt = '' }
  # bash `$(cat file)` strips trailing newlines; match that so the CLI
  # argument is identical across shells.
  $prompt = $prompt.Replace("`r`n", "`n").TrimEnd("`n")

  $cliArgs = @($spec.Args) + @($prompt)
  $result = Invoke-FamilyCli $bin $cliArgs
  $out = [string]$result.Out
  $status = Classify-Output $result.Code $out

  if ($status -eq 'ok') {
    if ([string]::IsNullOrEmpty($out)) {
      Emit $Family $display 'error' 'no' 'CLI produced no output.'
      return
    }
    $script:LAST_PANEL_OK = $true
    Emit $Family $display 'ok' 'yes' $out
    return
  }
  Emit $Family $display $status 'no' $out
}

if (-not $DotSourceOnly) {
  if ([string]::IsNullOrWhiteSpace($Family) -or [string]::IsNullOrWhiteSpace($PromptFile)) {
    [Console]::Error.WriteLine('usage: panel.ps1 <claude|codex> <prompt-file>')
    exit 2
  }
  Invoke-Panel $Family $PromptFile
  if ($script:LAST_PANEL_OK) { exit 0 } else { exit 1 }
}
