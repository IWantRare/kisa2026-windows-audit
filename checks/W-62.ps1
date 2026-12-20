#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-62 시작 프로그램 목록 분석 (KISA 2026, p.268)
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
 & $entry -Items 62 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 62 {
 $a=@(Get-CimInstance Win32_StartupCommand)
 $s=@(Services | Where-Object StartMode -EQ 'Auto')
 $a | Select-Object Name,Location,User | Export-Csv -LiteralPath (Join-Path $folder 'startup_inventory.csv') -NoTypeInformation -Encoding UTF8
 $s | Select-Object Name,State,StartMode | Export-Csv -LiteralPath (Join-Path $folder 'automatic_services_inventory.csv') -NoTypeInformation -Encoding UTF8
 Finding Manual "startup entries=$($a.Count); auto services=$($s.Count)" 'startup_inventory.csv 및 automatic_services_inventory.csv의 시작 항목/서비스를 승인 목록과 정기 검토 기록에 대조. 명령행 인수 미수집.'
}
