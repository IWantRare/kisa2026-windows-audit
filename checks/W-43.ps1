#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-43 이벤트 로그 파일 접근 통제 설정 (KISA 2026, p.240)
.DESCRIPTION
  직접 실행하면 이 항목만 진단하고 TXT 등 로컬 결과를 생성합니다.
  Invoke-KisaAudit.ps1로 실행하면 아래 점검 로직을 호출합니다.
  이 스크립트는 설정을 변경하지 않습니다.
#>
[CmdletBinding()]
param(
 [string]$ReportRoot = (Join-Path (Split-Path -Parent $PSScriptRoot) 'results'),
 [Parameter(DontShow=$true)][switch]$Internal
)
if (-not $Internal) {
 $entry = Join-Path (Split-Path -Parent $PSScriptRoot) 'Invoke-KisaAudit.ps1'
 if (-not (Test-Path -LiteralPath $entry)) { throw '전체 프로젝트 폴더가 필요합니다 (Invoke-KisaAudit.ps1 누락).' }
 & $entry -Items 43 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 43 {
 $dirs=@("$env:SystemRoot\System32\winevt\Logs")
 foreach($l in (Get-WinEvent -ListLog Application,System,Security)){
  if ($l.LogFilePath) {$dirs+=Split-Path ([Environment]::ExpandEnvironmentVariables($l.LogFilePath)) -Parent}
 }
 $dirs=@($dirs|Sort-Object -Unique); $bad=@()
 foreach($p in $dirs){if (AllowsEveryone $p){$bad+=$p}}
 Judge ($bad.Count -eq 0) "dirs=$($dirs -join '; '); Everyone allow=$($bad -join '; ')" '이벤트 로그 디렉터리 ACL 기준. 파일별 ACL과 채널 접근권한은 별도 확인.'
}
