#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-57 로그온 시 경고 메시지 설정 (KISA 2026, p.259)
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
 & $entry -Items 57 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 57 {
 $title=Val $sys 'legalnoticecaption';$msg=Val $sys 'legalnoticetext'
 Judge (-not [string]::IsNullOrWhiteSpace([string]$title) -and -not [string]::IsNullOrWhiteSpace([string]$msg)) "caption present=$(-not [string]::IsNullOrWhiteSpace([string]$title)); text present=$(-not [string]::IsNullOrWhiteSpace([string]$msg))" '제목과 본문 설정 및 기관 승인 문구 확인.'
}
