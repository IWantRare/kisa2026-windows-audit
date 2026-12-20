#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-06 관리자 그룹에 최소한의 사용자 포함 (KISA 2026, p.182)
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
 & $entry -Items 6 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 6 {
 $a = @(Get-LocalGroupMember -SID $administrators)
 $names=($a | ForEach-Object {"$($_.Name) [$($_.ObjectClass)]"}) -join '; '
 if ($a.Count -le 1) { Finding Good "count=$($a.Count); $names" '직접 구성원 수 기준. 실제 관리자 권한과 업무 연속성도 확인.' }
 else { Finding Manual "count=$($a.Count); $names" '계정/그룹별 업무 필요성 및 중첩 도메인 그룹 확인.' }
}
