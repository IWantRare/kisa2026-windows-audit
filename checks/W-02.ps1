#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-02 Guest 계정 비활성화 (KISA 2026, p.178)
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
 & $entry -Items 2 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 2 {
 $a = @(Get-LocalUser | Where-Object {$_.SID.Value -match '-501$'})
 if ($a.Count -ne 1) { throw 'Guest RID 501 not uniquely found' }
 Judge (-not $a[0].Enabled) "RID501 enabled=$($a[0].Enabled)" '기본 Guest 계정 사용 안 함 여부 확인.'
}
