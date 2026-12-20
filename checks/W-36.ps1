#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-36 원격터미널 접속 타임아웃 설정 (KISA 2026, p.230)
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
 & $entry -Items 36 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 36 {
 if (-not (RdpAllowed)) { Finding 'N/A' 'RDP disabled' '원격터미널 미사용.' }
 else {
  $v=Val $rdppol 'MaxIdleTime'
  if ($null -eq $v) { Finding Manual "Machine GPO MaxIdleTime absent; listener=$(Display (Val $rdptcp 'MaxIdleTime'))" 'RDP 세션 컬렉션/사용자/유효 정책 확인. 유휴 1~30분.'
  } else { Judge ([long]$v -gt 0 -and [long]$v -le 1800000) "MaxIdleTime=$v ms" '유휴 1~30분(1,800,000ms 이하); 0은 무제한.' }
 }
}
