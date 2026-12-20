#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-42 이벤트 로그 관리 설정 (KISA 2026, p.239)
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
 & $entry -Items 42 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 42 {
 $logs=@(Get-WinEvent -ListLog Application,System,Security)
 if ($logs.Count -ne 3) { throw 'Expected 3 event logs' }
 $e=($logs | ForEach-Object {"$($_.LogName):$($_.MaximumSizeInBytes) bytes/$($_.LogMode)"}) -join '; '
 if (@($logs | Where-Object {$_.MaximumSizeInBytes -lt 10485760}).Count) { Finding Vulnerable $e '로그별 최소 10,240KB 필요. 90일 보존/대체 통제도 확인.' }
 else { Finding Manual $e '크기 충족. 현대 EVTX는 날짜 기반 덮어쓰기 설정과 차이가 있어 90일 보존/중앙 로그/회전 절차 확인.' }
}
