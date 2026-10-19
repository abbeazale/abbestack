$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
. ./scripts/panel.ps1 -DotSourceOnly

$fails = 0
function Check($desc, $expected, $actual) {
  if ($expected -eq $actual) { Write-Host "ok   $desc" }
  else { Write-Host "FAIL $desc (expected $expected, got $actual)"; $script:fails++ }
}

Check 'clean success' 'ok' (Classify-Output 0 'PONG')
$quota = "ERROR: You've hit your usage limit."
Check 'codex quota wall'      'quota'          (Classify-Output 1 $quota)
Check 'quota text with exit 0' 'quota'         (Classify-Output 0 $quota)
Check 'not logged in'         'unauthenticated' (Classify-Output 1 'Not logged in - Please run /login')
Check 'generic failure'       'error'          (Classify-Output 1 'segmentation fault')
Check 'rate limit phrasing' 'quota' (Classify-Output 1 'Error 429: too many requests')
Check 'auth phrasing' 'unauthenticated' (Classify-Output 1 'invalid API key provided')
Check 'bare 429 in body is not quota' 'ok' (Classify-Output 0 'reviewed 429 lines, no issues')
Check 'quota in prose is not quota' 'ok' (Classify-Output 0 'the quota system looks well designed')
$longReview = (1..40 | ForEach-Object { "Finding ${_}: the retry loop has no rate limit backoff and no quota check." }) -join "`n"
Check 'long review naming rate limit is ok' 'ok' (Classify-Output 0 $longReview)
Check 'long output with failing exit still reads quota' 'quota' (Classify-Output 1 $longReview)

if ($fails -gt 0) { Write-Host "`n$fails failed"; exit 1 }
Write-Host "`nall passed"
