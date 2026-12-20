#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-11 로컬 로그온 허용 (KISA 2026, p.191)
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
 & $entry -Items 11 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 11 {
 $p=Policy 'SeInteractiveLogonRight'
 if ($null -eq $p) { Finding Manual 'SeInteractiveLogonRight not exported' '유효 로컬 로그온 권한 확인.' }
 else {
  $ids=@(SidList $p); $allowed=@($administrators,'S-1-5-17')
  $bad=@($ids | Where-Object {$_ -notin $allowed})
  Judge ($bad.Count -eq 0 -and $ids.Count -gt 0) "SIDs=$($ids -join ', ')" 'Administrators 및 IIS IUSR 외 계정/그룹 포함 여부 확인. 운영 예외는 별도 승인.'
 }
}
