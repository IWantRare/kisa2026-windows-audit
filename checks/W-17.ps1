#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-17 하드디스크 기본 공유 제거 (KISA 2026, p.198)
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
 & $entry -Items 17 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 17 {
 $v=Val $smb 'AutoShareServer'
 $shares=@(Get-SmbShare | Where-Object Name -Match '^(ADMIN\$|[A-Z]\$)$')
 Judge ($null -ne $v -and [int]$v -eq 0 -and $shares.Count -eq 0) "AutoShareServer=$(Display $v); administrative disk shares=$($shares.Name -join ', ')" '관리 목적 공유 예외 및 백업/유지보수 영향 검토. IPC$는 디스크 공유가 아님.'
}
