#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-25 DNS Zone Transfer 설정 (KISA 2026, p.214)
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
 & $entry -Items 25 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 25 {
 if (-not (Running 'DNS')) { if (@(Listening @(53)).Count -or @(Listening @(53) -Udp).Count) {Finding Manual 'TCP/UDP 53 listener; native DNS not running' '타사 DNS 영역 전송 설정 확인.'} else {Finding Good (ServiceInfo @('DNS')) 'DNS 역할 서비스 미구동 기준.'} }
 else {
  $zones=@(Get-DnsServerZone | Where-Object {$_.ZoneType -eq 'Primary'})
  $bad=@($zones | Where-Object {$_.SecureSecondaries -eq 'TransferAnyServer'})
  $unknown=@($zones | Where-Object {$_.SecureSecondaries -notin @('NoTransfer','TransferToSecureServers','TransferToZoneNameServer','TransferAnyServer')})
  $nsOnly=@($zones | Where-Object {$_.SecureSecondaries -eq 'TransferToZoneNameServer'})
  $empty=@($zones | Where-Object {$_.SecureSecondaries -eq 'TransferToSecureServers' -and @($_.SecondaryServers | Where-Object {$_}).Count -eq 0})
  $e=($zones | ForEach-Object {"$($_.ZoneName):$($_.SecureSecondaries)"}) -join '; '
  if ($bad.Count) { Finding Vulnerable $e '모든 서버 영역 전송 허용 금지.' }
  elseif ($unknown.Count -or $nsOnly.Count -or $empty.Count -or -not $zones.Count) { Finding Manual $e '허용된 특정 DNS 서버 및 모든 영역 확인.' }
  else { Finding Good $e '주 영역의 전송 차단 또는 특정 서버 제한 확인. 승인 목록 대조.' }
 }
}
