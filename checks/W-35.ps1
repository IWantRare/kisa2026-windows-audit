#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-35 불필요한 ODBC/OLE-DB 데이터 소스와 드라이브 제거 (KISA 2026, p.229)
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
 & $entry -Items 35 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 35 {
 $d=@(Get-OdbcDsn -DsnType System)
 $drivers=@(Get-OdbcDriver)
 if (-not $d.Count) { Finding Manual "system DSN count=0; driver count=$($drivers.Count)" '앱별 OLE-DB/DSN-less 연결 및 불필요 드라이버 확인.' }
 else { Finding Manual "system DSN count=$($d.Count); names=$($d.Name -join ', '); driver count=$($drivers.Count)" '시스템 DSN 및 드라이버 실제 사용 여부를 승인 앱 목록과 비교.' }
}
