#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-55 사용자가 프린터 드라이버를 설치할 수 없게 함 (KISA 2026, p.256)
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
 & $entry -Items 55 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 55 {
 $legacyPath='HKLM:\SYSTEM\CurrentControlSet\Control\Print\Providers\LanMan Print Services\Servers'
 if (-not $serverProfile.Is2025) {
  return (RegCheck $legacyPath 'AddPrinterDrivers' 1 '장치: 일반 사용자 프린터 드라이버 설치 제한. Point and Print 정책도 별도 확인.')
 }
 $legacy=Val $legacyPath 'AddPrinterDrivers'
 $modern=Val 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\PointAndPrint' 'RestrictDriverInstallationToAdministrators'
 $e="AddPrinterDrivers=$(Display $legacy); RestrictDriverInstallationToAdministrators=$(Display $modern); Spooler=$(ServiceInfo @('Spooler'))"
 if ($null -ne $modern -and [int]$modern -eq 0) {
  Finding Vulnerable $e '2025 확장 기준: Point and Print의 관리자 제한이 명시적으로 비활성화. Microsoft KB5005652 및 실제 인쇄 역할 확인.'
 } elseif ($null -ne $legacy -and [int]$legacy -eq 0) {
  Finding Vulnerable $e 'KISA 원문 장치 정책 미충족. 최신 Point and Print 통제 및 운영 예외 별도 확인.'
 } elseif ($null -ne $legacy -and [int]$legacy -eq 1 -and ($null -eq $modern -or [int]$modern -eq 1)) {
  Finding Good $e 'KISA 장치 정책 충족. 최신 누적 업데이트에서는 Point and Print 값 미정의 시 관리자 제한 기본값 1로 동작하나 실제 인쇄 역할 및 유효 정책 별도 확인.'
 } else {
  Finding Manual $e 'KISA 레거시 장치 정책 미정의/미확인. Point and Print 관리자 제한 및 Spooler 사용 여부, 기관 승인 대체 통제 확인.'
 }
}
