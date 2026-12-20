#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-56 SMB 세션 중단 관리 설정 (KISA 2026, p.257)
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
 & $entry -Items 56 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 56 {
 $c=Get-SmbServerConfiguration
 $extra=if ($serverProfile.Is2025) { "; $(Smb2025Evidence $c)" } else { "" }
 if ($null -eq $c.EnableForcedLogoff -or $null -eq $c.AutoDisconnectTimeout) { Finding Manual "SMB forced logoff / idle configuration incomplete$extra" '유효 정책 확인.' }
 else { Judge ([bool]$c.EnableForcedLogoff -and [long]$c.AutoDisconnectTimeout -ge 0 -and [long]$c.AutoDisconnectTimeout -le 15) "EnableForcedLogoff=$($c.EnableForcedLogoff); AutoDisconnectTimeout=$($c.AutoDisconnectTimeout) min$extra" '로그온 시간 만료 시 끊기 및 유휴 15분 이하.' }
}
