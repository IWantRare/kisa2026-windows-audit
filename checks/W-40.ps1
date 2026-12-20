#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-40 정책에 따른 시스템 로깅 설정 (KISA 2026, p.235)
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
 & $entry -Items 40 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 40 {
 $m=SecMap
 $requirements=@{AuditAccountManage=2;AuditAccountLogon=3;AuditPrivilegeUse=3;AuditDSAccess=2;AuditLogonEvents=3;AuditPolicyChange=3}
 $v=Val $lsa 'SCENoApplyLegacyAuditPolicy'
 $a=@(& "$env:SystemRoot\System32\auditpol.exe" /get /category:* /r)
 if ($LASTEXITCODE -ne 0) { throw "auditpol failed ($LASTEXITCODE)" }
 $e=($requirements.Keys|Sort-Object|ForEach-Object {"$_=$(Display $m[$_])"}) -join '; '
 # A report file is locally written for evidence, not a policy change.
 $a | Set-Content -LiteralPath (Join-Path $folder 'auditpol_effective.csv') -Encoding UTF8
 if ($null -eq $v -or [int]$v -ne 0 -or @($requirements.Keys|Where-Object {-not $m.ContainsKey($_)}).Count) { Finding Manual "$e; advanced override=$(Display $v)" 'auditpol_effective.csv의 유효 고급 감사정책을 가이드 권고 항목(계정 관리/로그온/권한 사용/DS/정책 변경)과 매핑.' }
 else {
  $bad=@($requirements.Keys|Where-Object { (([int]$m[$_]) -band $requirements[$_]) -ne $requirements[$_] })
  Judge ($bad.Count -eq 0) "$e; missing bits=$($bad -join ', ')" '레거시 감사 정책 권고 비트 충족 여부. 고급 감사 정책 영향 여부도 확인.'
 }
}
