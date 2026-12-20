#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-29 불필요한 SNMP 서비스 구동 점검 (KISA 2026, p.220)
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
 & $entry -Items 29 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 29 {
 if (-not (Running 'SNMP')) { if (@(Listening @(161) -Udp).Count) {Finding Manual 'UDP 161 listener; native SNMP not running' '타사 SNMP 에이전트 및 필요성 확인.'} else {Finding Good (ServiceInfo @('SNMP')) 'Windows SNMP 서비스 미구동. 비표준 타사 에이전트 확인.'} }
 else { Finding Manual 'SNMP running' 'SNMP 사용 필요성과 커뮤니티 설정 및 승인 호스트를 확인.' }
}
