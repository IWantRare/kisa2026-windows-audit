#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-41 NTP 및 시각 동기화 설정 (KISA 2026, p.237)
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
 & $entry -Items 41 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 41 {
 $svc=Service 'W32Time'
 $type=Val 'HKLM:\SYSTEM\CurrentControlSet\Services\W32Time\Parameters' 'Type'
 $pt=Val 'HKLM:\SOFTWARE\Policies\Microsoft\W32Time\Parameters' 'Type'
 if ($null -ne $pt) {$type=$pt}
 $a=@(& "$env:SystemRoot\System32\w32tm.exe" /query /source 2>&1); $code=$LASTEXITCODE
 $e="W32Time=$($svc.State)/$($svc.StartMode); Type=$(Display $type); source=$($a -join ' '); queryExit=$code"
 if ($null -ne $type -and $type -eq 'NoSync' -and -not $cs.PartOfDomain) { Finding Vulnerable $e '시간 동기화 설정 없음. 승인된 시간 소스 확인.' }
 else { Finding Manual $e 'NTP/도메인/하이퍼바이저 승인 시각원, 최근 정상 동기화 및 실제 오차 확인.' }
}
