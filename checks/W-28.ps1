#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-28 터미널 서비스 암호화 수준 설정 (KISA 2026, p.218)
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
 & $entry -Items 28 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 28 {
 if (-not (RdpAllowed)) { Finding Good 'RDP disabled' '원격 데스크톱 미사용.' }
 else {
  $v=Val $rdppol 'MinEncryptionLevel'; $src='policy'
  if ($null -eq $v) { $v=Val $rdptcp 'MinEncryptionLevel'; $src='listener' }
  $extra=''
  if ($serverProfile.Is2025) {
   $schannel='HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols'
   $tls10=Val "$schannel\TLS 1.0\Server" 'Enabled'
   $tls11=Val "$schannel\TLS 1.1\Server" 'Enabled'
   $extra="; TLS1.0/1.1 Server Enabled overrides=$(Display $tls10)/$(Display $tls11) (not set=check OS defaults and effective application settings)"
  }
  if ($null -eq $v) { Finding Manual "RDP encryption level unavailable$extra" 'RDP 유효 암호화 수준 확인.' }
  else { Judge ([int]$v -in @(2,3,4)) "MinEncryptionLevel=$v ($src)$extra" '클라이언트 호환(2) 이상, NLA/TLS 설정 별도 점검. TLS 증적은 W-28 단일 합격 기준을 대체하지 않음.' }
 }
}
