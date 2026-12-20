#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-45 백신 프로그램 설치 (KISA 2026, p.242)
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
 & $entry -Items 45 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 45 {
 if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {
  $m=Get-MpComputerStatus
  if ($m.AntivirusEnabled -and $m.AMServiceEnabled) { Finding Good 'Microsoft Defender antivirus and service enabled' 'Defender 설치/가동 확인.' }
  else { Finding Manual "Defender AntivirusEnabled=$($m.AntivirusEnabled); AMServiceEnabled=$($m.AMServiceEnabled)" '승인된 타사 백신 또는 Defender 설치 및 상태 확인.' }
 } else { Finding Manual 'Defender status cmdlet unavailable' '타사 백신 설치 및 정상 동작 증빙 확인(서버에서 SecurityCenter2에 의존하지 않음).' }
}
