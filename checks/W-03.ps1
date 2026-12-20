#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-03 불필요한 계정 제거 (KISA 2026, p.179)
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
 & $entry -Items 3 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 3 {
 $a = @(Get-LocalUser | Select-Object Name,Enabled,LastLogon)
 Finding Manual (($a | ForEach-Object {"$($_.Name):Enabled=$($_.Enabled),LastLogon=$($_.LastLogon)"}) -join '; ') '승인된 계정 목록, 퇴직/휴직, 서비스 계정 용도와 대조. 로그온 기록 없음만으로 불필요 판정하지 않음.'
}
