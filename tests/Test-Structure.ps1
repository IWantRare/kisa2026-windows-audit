#requires -Version 5.1
<#
Parse every PS1 file without executing checks or accessing system settings.
No administrator privileges required for this structural test.
#>
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$entry=Join-Path $root 'Invoke-KisaAudit.ps1'
$checks=@(Get-ChildItem -LiteralPath (Join-Path $root 'checks') -Filter 'W-*.ps1' -File)
if (-not (Test-Path -LiteralPath $entry)) { throw 'Missing audit entry point.' }
if ($checks.Count -ne 64) { throw "Expected 64 check scripts, found $($checks.Count)." }
foreach ($i in 1..64) {
 $name='W-{0:D2}.ps1' -f $i
 $file=Join-Path (Join-Path $root 'checks') $name
 if (-not (Test-Path -LiteralPath $file)) {throw "Missing $name"}
 $source=Get-Content -LiteralPath $file -Raw
 if ([regex]::Matches($source,('(?m)^AuditRun\s+{0}\s+\{{' -f $i)).Count -ne 1) {
  throw "Wrong or duplicate AuditRun ID in $name"
 }
}
$files=@(Get-ChildItem -LiteralPath $root -Recurse -Filter '*.ps1' -File | Where-Object {$_.FullName -notlike '*\results\*'})
$failures=@()
foreach ($file in $files) {
 $tokens=$null
 $parseErrors=$null
 $null=[System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$parseErrors)
 if ($parseErrors.Count -gt 0) {
  foreach ($e in $parseErrors) { $failures += "$($file.FullName):$($e.Extent.StartLineNumber): $($e.Message)" }
 }
}
if ($failures.Count) {
 $failures | ForEach-Object {Write-Host $_ -ForegroundColor Red}
 throw "$($failures.Count) parse error(s)."
}
Write-Host "PASS: 64 unique checks, $($files.Count) PowerShell files parsed successfully." -ForegroundColor Green
Write-Host 'Note: this is syntax/structure validation, not Windows runtime verification.'
