#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-14 원격터미널 접속 가능한 사용자 그룹 제한 (KISA 2026, p.194)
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
 & $entry -Items 14 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 14 {
 if (-not (RdpAllowed)) { Finding Good 'RDP denied by effective machine setting' '원격 접속 미사용 기준.' }
 else {
  $a=@(Get-LocalGroupMember -SID 'S-1-5-32-555')
  $rights=Policy 'SeRemoteInteractiveLogonRight'; $deny=Policy 'SeDenyRemoteInteractiveLogonRight'
  Finding Manual "RDP enabled; Remote Desktop Users=$($a.Name -join ', '); Allow=$(Display $rights); Deny=$(Display $deny)" '관리자 이외 승인된 별도 계정 및 허용/거부 권한, 중첩 그룹을 대조.'
 }
}
