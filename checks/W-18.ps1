#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-18 불필요한 서비스 제거 (KISA 2026, p.200)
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
 & $entry -Items 18 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 18 {
 $names=@('Alerter','wuauserv','ClipSrv','Browser','CryptSvc','Dhcp','TrkWks','TrkSvr','Dnscache','WerSvc','ERSvc','HidServ','ImapiService','Irmon','Messenger','mnmsrvc','WmdmPmSp','Spooler','RemoteRegistry','SimpTcp','upnphost','WZCSVC','WlanSvc')
 $active=@(Services | Where-Object { $names -contains $_.Name -and $_.State -eq 'Running' })
 if ($active.Count -eq 0) { Finding Good 'No listed services running' '가이드 예시 목록 기준; 기타 서비스 필요성도 검토.' }
 else { Finding Manual "Running candidates: $($active.Name -join ', ')" '서버 역할 및 승인 목록과 대조. DNS Client, CryptSvc, Windows Update 등 필수 서비스 무조건 중지 금지.' }
}
