#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-60 보안 채널 데이터 디지털 암호화 또는 서명 (KISA 2026, p.265)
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
 & $entry -Items 60 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 60 {
 if (-not $cs.PartOfDomain) {Finding 'N/A' 'Server is not domain-joined' '도메인 가입 시 다시 점검.'}
 else {
  $p='HKLM:\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters'
  $n=@('RequireSignOrSeal','SealSecureChannel','SignSecureChannel');$v=@{}
  foreach($k in $n){$v[$k]=Val $p $k}
  $e=($n|ForEach-Object {"$_=$(Display $v[$_])"}) -join '; '
  if (@($n|Where-Object {$null -eq $v[$_]}).Count){Finding Manual $e '유효 도메인 보안 채널 정책 확인.'}
  else{Judge (@($n|Where-Object {[int]$v[$_] -ne 1}).Count -eq 0) $e '세 보안 채널 정책 모두 활성화.'}
 }
}
