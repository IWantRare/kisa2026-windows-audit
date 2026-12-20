#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-33 HTTP/FTP/SMTP 배너 차단 (KISA 2026, p.225)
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
 & $entry -Items 33 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 33 {
 $p=@(Listening @(21,25,80,443,465,587,990,8080,8443))
 $extra=if ($serverProfile.Is2025) {'; built-in SMTP feature removed in Server 2025; third-party SMTP may still exist'}else{''}
 if ($p.Count -or (Running 'W3SVC') -or (Running 'FTPSVC') -or (Running 'SMTPSVC')) { Finding Manual "Candidate TCP ports=$($p.LocalPort | Sort-Object -Unique)$extra" '승인된 테스트로 실제 HTTP 응답 헤더/FTP/SMTP 배너 및 비표준 포트 점검.' }
 else { Finding 'N/A' "No standard web/FTP/SMTP listener detected$extra" '비표준 포트 및 타사 앱 확인.' }
}
