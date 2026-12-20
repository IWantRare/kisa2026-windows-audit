#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-27 최신 Windows OS Build 버전 적용 (KISA 2026, p.217)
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
 & $entry -Items 27 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 27 {
 Finding Manual "OS build=$($os.BuildNumber).$($cv.UBR); DisplayVersion=$($cv.DisplayVersion)" "Microsoft $($serverProfile.Name) 릴리스 정보의 승인된 최신 누적 업데이트 빌드 및 적용 절차와 비교. https://learn.microsoft.com/en-us/windows/release-health/windows-server-release-info"
}
