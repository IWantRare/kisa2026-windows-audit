#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-20 NetBIOS 바인딩 서비스 구동 점검 (KISA 2026, p.205)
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
 & $entry -Items 20 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 20 {
 $a=@(Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=True')
 if ($a.Count -eq 0) { Finding Manual 'No IP-enabled adapters' '활성 NIC 확인.' }
 else {
  $e=($a | ForEach-Object {"$($_.Description):TcpipNetbiosOptions=$($_.TcpipNetbiosOptions)"}) -join '; '
  if (@($a | Where-Object {$_.TcpipNetbiosOptions -eq 1}).Count) { Finding Vulnerable $e 'TCP/IP NetBIOS 바인딩 비활성화(값 2), 역할 영향 확인.' }
  elseif (@($a | Where-Object {$_.TcpipNetbiosOptions -ne 2}).Count) { Finding Manual $e '0(DHCP 의존) 또는 알 수 없는 값: 실제 NetBIOS 사용 여부 확인.' }
  else { Finding Good $e '활성 IP NIC의 NetBIOS 비활성화 확인.' }
 }
}
