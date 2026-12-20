#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-39 백신 프로그램 업데이트 (KISA 2026, p.234)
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
 & $entry -Items 39 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 39 {
 if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {
  $a=Get-MpComputerStatus
  Finding Manual "Defender enabled=$($a.AntivirusEnabled); engine=$($a.AMEngineVersion); signature updated=$($a.AntivirusSignatureLastUpdated); signature age=$($a.AntivirusSignatureAge)" '최신 엔진/서명 버전과 비교. 타사 백신 및 망분리 업데이트 절차 확인.'
 } else { Finding Manual 'Defender cmdlet unavailable' '타사 백신의 최신 엔진 및 서명, 업데이트 절차 확인.' }
}
