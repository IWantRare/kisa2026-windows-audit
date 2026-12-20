#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-59 LAN Manager 인증 수준 (KISA 2026, p.263)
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
 & $entry -Items 59 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 59 {
 $v=Val $lsa 'LmCompatibilityLevel'
 if ($serverProfile.Is2025) {
  $e="LmCompatibilityLevel=$(Display $v); NTLMv1 protocol removed in Server 2025; NTLMv2 remains deprecated"
  if ($null -ne $v -and [int]$v -in @(3,4,5)) {
   return (Finding Good $e 'KISA 유추 기준 NTLMv2 응답 수준 충족. Kerberos/Negotiate 마이그레이션 및 타사 인증 통제는 별도 확인.')
  }
  return (Finding Manual $e '2025는 NTLMv1 프로토콜이 제거되어 구형 레지스트리 값만으로 실제 NTLMv1 허용을 판단할 수 없음. 유효 인증 정책 및 KISA 명시 기준을 별도 검토.')
 }
 if ($null -eq $v) {Finding Manual 'LmCompatibilityLevel=<not set>' '유효 LAN Manager 인증 수준 확인.'}
 else {Judge ([int]$v -in @(3,4,5)) "LmCompatibilityLevel=$v" 'NTLMv2 응답만 보내기 이상(3~5).'}
}
