#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-30 SNMP Community String 복잡성 설정 (KISA 2026, p.221)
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
 & $entry -Items 30 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 30 {
 if (-not (Running 'SNMP')) { if (@(Listening @(161) -Udp).Count) {Finding Manual 'UDP 161 listener; native SNMP not running' '타사 SNMP 인증/접근 제어 확인.'} else {Finding Good 'Windows SNMP not running' '비표준 타사 SNMP 미사용 확인.'} }
 else {
  $p="$snmp\ValidCommunities"
  if (-not (Test-Path -LiteralPath $p)) { Finding Manual 'SNMP running; ValidCommunities absent' '유효 인증 설정 검토.' }
  else {
   $a=@((Get-Item -LiteralPath $p).GetValueNames() | Where-Object {$_})
   if (-not $a.Count) { Finding Manual 'SNMP running; no registry community names' '인증 설정 확인.' }
   else { Judge (@($a|Where-Object {$_ -in @('public','private')}).Count -eq 0) "community count=$($a.Count); default names detected=$(@($a|Where-Object {$_ -in @('public','private')}).Count)" '기본 문자열 금지. 실제 커뮤니티 값은 보고서에 기록하지 않음.' }
  }
 }
}
