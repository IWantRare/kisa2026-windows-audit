#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-63 도메인 컨트롤러-사용자의 시간 동기화 (KISA 2026, p.269)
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
 & $entry -Items 63 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 63 {
 if (-not $cs.PartOfDomain) {Finding 'N/A' 'Standalone server' '도메인 가입 시 Kerberos 정책 재점검.'}
 else {
  $v=IntPolicy 'MaxClockSkew'
  if ($null -eq $v) {Finding Manual 'MaxClockSkew not exported on member server' '도메인 DC의 유효 Kerberos 정책(GPMC)에서 최대 허용 오차 확인.'}
  else {Finding Manual "Local export MaxClockSkew=$v minutes" '실제 도메인 DC 유효 Kerberos 정책 5분 이하 및 시각 동기화 확인.'}
 }
}
