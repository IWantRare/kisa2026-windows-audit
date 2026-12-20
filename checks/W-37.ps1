#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-37 예약된 작업에 의심스러운 명령이 등록되어 있는지 점검 (KISA 2026, p.232)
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
 & $entry -Items 37 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 37 {
 $a=@(Get-ScheduledTask)
 $a | Select-Object TaskPath,TaskName,State | Export-Csv -LiteralPath (Join-Path $folder 'scheduled_tasks_inventory.csv') -NoTypeInformation -Encoding UTF8
 $enabled=@($a|Where-Object State -ne 'Disabled')
 Finding Manual "tasks=$($a.Count); enabled=$($enabled.Count); non-Microsoft paths=$(@($enabled|Where-Object TaskPath -NotLike '\Microsoft\*').Count)" 'scheduled_tasks_inventory.csv를 참고하여 작업 스케줄러 실행 파일/인수/계정/트리거와 정기 검토 기록 검증. 민감 인수는 수집하지 않음.'
}
