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
. (Join-Path (Join-Path $root 'lib') 'Platform.ps1')
$p22=Get-KisaServerProfile -BuildNumber '20348' -ProductType 3 -InstallationType 'Server'
$p25=Get-KisaServerProfile -BuildNumber '26100' -ProductType 3 -InstallationType 'Server Core'
if ($p22.Year -ne 2022 -or $p22.Is2025 -or $p22.IsServerCore) {throw 'Server 2022 profile classification failed.'}
if ($p25.Year -ne 2025 -or -not $p25.Is2025 -or -not $p25.IsServerCore) {throw 'Server 2025 profile classification failed.'}
$unsupported=@(
 @{BuildNumber='26100';ProductType=1},
 @{BuildNumber='26100';ProductType=2},
 @{BuildNumber='20348';ProductType=2},
 @{BuildNumber='17763';ProductType=3},
 @{BuildNumber='99999';ProductType=3}
)
foreach($item in $unsupported){
 $rejected=$false
 try { $null=Get-KisaServerProfile @item } catch { $rejected=$true }
 if (-not $rejected) {throw "Unsupported platform was accepted: $($item.BuildNumber)/$($item.ProductType)"}
}
Write-Host "PASS: 64 unique checks, $($files.Count) PowerShell files parsed successfully." -ForegroundColor Green
Write-Host 'PASS: Server 2022/2025 identification; DC, Windows client and unsupported build rejection.' -ForegroundColor Green
Write-Host 'Note: this is syntax/structure validation, not Windows runtime verification.'
