#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-01 Administrator 계정 이름 변경 등 보안성 강화 (KISA 2026, p.177)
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
 & $entry -Items 1 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 1 {
 $a = @(Get-LocalUser | Where-Object {$_.SID.Value -match '-500$'})
 if ($a.Count -ne 1) { throw 'Built-in administrator RID 500 not uniquely found' }
 if ($a[0].Name -ine 'Administrator') { Finding Good "RID500 renamed; enabled=$($a[0].Enabled)" '이름 변경 기준 충족. 비밀번호 자체는 검사하지 않음.' }
 else { Finding Manual "RID500 uses default name; enabled=$($a[0].Enabled)" '관리자 이름 변경 또는 실제 강화 비밀번호 적용 증빙 확인. 비밀번호는 수집하지 않음.' }
}
