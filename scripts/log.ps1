# Append one decision row to a TSV log. Writes the header on first use.
# usage: log.ps1 <logfile> <phase> <decision> <why> <evidence> <result>
param(
  [Parameter(Mandatory, Position = 0)] [string] $Logfile,
  [Parameter(Mandatory, Position = 1)] [string] $Phase,
  [Parameter(Mandatory, Position = 2)] [string] $Decision,
  [Parameter(Mandatory, Position = 3)] [string] $Why,
  [Parameter(Mandatory, Position = 4)] [string] $Evidence,
  [Parameter(Mandatory, Position = 5)] [string] $Result
)

$ErrorActionPreference = 'Stop'

# Collapse tabs and newlines so one row stays one row, and neutralise
# leading characters a spreadsheet would evaluate as a formula.
function Clean([string] $Value) {
  $v = $Value -replace "[`t`r`n]", ' '
  if ($v -match '^[=+@-]') { return "'" + $v }
  return $v
}

$dir = Split-Path -Parent $Logfile
if ($dir) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }

# Append, never truncate: if the empty check ever misfires, the header lands
# mid-file instead of wiping the log.
if (-not (Test-Path -LiteralPath $Logfile) -or (Get-Item -LiteralPath $Logfile).Length -eq 0) {
  [System.IO.File]::AppendAllText(
    $Logfile,
    "ts`tphase`tdecision`twhy`tevidence`tresult`n",
    [System.Text.UTF8Encoding]::new($false)
  )
}

$ts = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')
$row = ($ts, (Clean $Phase), (Clean $Decision), (Clean $Why), (Clean $Evidence), (Clean $Result)) -join "`t"
[System.IO.File]::AppendAllText($Logfile, $row + "`n", [System.Text.UTF8Encoding]::new($false))
