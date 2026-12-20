#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-31 SNMP Access Control 설정 (KISA 2026, p.222)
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
 & $entry -Items 31 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 31 {
 if (-not (Running 'SNMP')) { if (@(Listening @(161) -Udp).Count) {Finding Manual 'UDP 161 listener; native SNMP not running' '타사 SNMP 인증/접근 제어 확인.'} else {Finding Good 'Windows SNMP not running' '비표준 타사 SNMP 미사용 확인.'} }
 else {
  $p="$snmp\PermittedManagers"
  $gp='HKLM:\SOFTWARE\Policies\SNMP\Parameters\PermittedManagers'
  if (Test-Path -LiteralPath $gp) { $p=$gp }
  if (Test-Path -LiteralPath $p) {
   $k=Get-Item -LiteralPath $p
   $v=@($k.GetValueNames() | ForEach-Object {$k.GetValue($_)} | Where-Object {-not [string]::IsNullOrWhiteSpace([string]$_)})
  } else { $v=@() }
  Judge ($v.Count -gt 0 -and @($v | Where-Object {$_ -in @('*','0.0.0.0','::')}).Count -eq 0) "PermittedManagers count=$($v.Count)" '특정 승인된 관리자 호스트만 허용. 호스트 목록과 실제 유효 정책 확인.'
 }
}
