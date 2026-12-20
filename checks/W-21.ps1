#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-21 암호화되지 않는 FTP 서비스 비활성화 (KISA 2026, p.207)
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
 & $entry -Items 21 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 21 {
 if (FtpPresent) {
  Finding Manual (ServiceInfo @('FTPSVC','sshd')) 'FTP/FTPS 서버 전체 사이트의 제어·데이터 채널 TLS 필수 적용 및 사용자 인증 확인. SFTP와 일반 FTP 구분.'
 } else { Finding Good 'No FTPSVC running or TCP 21/990 listener' '기본 FTP 미구동 기준. 비표준 포트/타사 앱 별도 확인.' }
}
