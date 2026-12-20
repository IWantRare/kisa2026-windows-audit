#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-09 비밀번호 관리 정책 설정 (KISA 2026, p.187)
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
 & $entry -Items 9 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 9 {
 $n=@('PasswordComplexity','PasswordHistorySize','MinimumPasswordLength','MinimumPasswordAge','MaximumPasswordAge')
 $v=@{}; foreach($k in $n){$v[$k]=IntPolicy $k}
 $e=($n | ForEach-Object {"$_=$(Display $v[$_])"}) -join '; '
 if (@($n | Where-Object {$null -eq $v[$_]}).Count) { Finding Manual $e '누락된 유효 암호 정책 확인.' }
 else { Judge ($v.PasswordComplexity -eq 1 -and $v.PasswordHistorySize -ge 4 -and $v.MinimumPasswordLength -ge 8 -and $v.MinimumPasswordAge -ge 1 -and $v.MaximumPasswordAge -ge $v.MinimumPasswordAge -and $v.MaximumPasswordAge -le 90) $e '복잡성 사용, 기억 4개 이상, 길이 8 이상, 최소 1일, 최대 90일 이하. 실제 암호는 검사하지 않음.' }
}
