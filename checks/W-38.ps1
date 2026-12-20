#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-38 주기적 보안 패치 및 벤더 권고사항 적용 (KISA 2026, p.233)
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
 & $entry -Items 38 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 38 {
 $a=@(Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10)
 Finding Manual (($a|ForEach-Object {"$($_.HotFixID) $($_.InstalledOn)"}) -join '; ') '패치 승인·검증·적용 절차, 최신 패치 이력과 누락 패치 대조. Get-HotFix 목록이 전체 업데이트를 보장하지 않음.'
}
