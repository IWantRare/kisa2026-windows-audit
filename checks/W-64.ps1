#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-64 윈도우 방화벽 설정 (KISA 2026, p.270)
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
 & $entry -Items 64 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 64 {
 $a=@(Get-NetFirewallProfile -PolicyStore ActiveStore)
 $e=($a|ForEach-Object {"$($_.Name):Enabled=$($_.Enabled)"}) -join '; '
 if (-not (Running 'MpsSvc')) {Finding Vulnerable "$e; MpsSvc not running" 'Windows 방화벽 서비스 실행 및 유효 프로필 확인.'}
 elseif (@($a|Where-Object {[string]$_.Enabled -eq 'False'}).Count) {Finding Vulnerable $e '도메인/개인/공용 프로필 모두 활성화. 원격 관리 접속 영향 검토.'}
 elseif ($a.Count -ne 3 -or @($a|Where-Object {[string]$_.Enabled -ne 'True'}).Count) {Finding Manual $e '3개 유효 프로필 및 실제 적용 확인.'}
 else {Finding Good $e '활성 정책 저장소 3개 방화벽 프로필 사용 확인.'}
}
