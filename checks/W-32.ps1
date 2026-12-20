#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-32 DNS 서비스 구동 점검 (KISA 2026, p.223)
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
 & $entry -Items 32 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 32 {
 if (-not (Running 'DNS')) { if (@(Listening @(53)).Count -or @(Listening @(53) -Udp).Count) {Finding Manual 'TCP/UDP 53 listener; native DNS not running' '타사 DNS 동적 업데이트 설정 확인.'} else {Finding Good (ServiceInfo @('DNS')) 'DNS 역할 미구동 기준.'} }
 else {
  $z=@(Get-DnsServerZone | Where-Object ZoneType -eq 'Primary')
  $e=($z|ForEach-Object {"$($_.ZoneName):$($_.DynamicUpdate)"}) -join '; '
  if (-not $z.Count -or @($z|Where-Object {$null -eq $_.DynamicUpdate}).Count) { Finding Manual $e '모든 주 영역의 동적 업데이트 확인.' }
  else { Judge (@($z|Where-Object {$_.DynamicUpdate -ne 'None'}).Count -eq 0) $e '동적 업데이트 없음 기준. AD 통합 Secure Update는 운영상 필요한 경우 별도 예외 승인.' }
 }
}
