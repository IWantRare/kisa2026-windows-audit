#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-08 계정 잠금 기간 설정 (KISA 2026, p.185)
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
 & $entry -Items 8 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 8 {
 $d=IntPolicy 'LockoutDuration'; $r=IntPolicy 'ResetLockoutCount'; $l=IntPolicy 'LockoutBadCount'
 $e="Duration=$(Display $d) min; Reset=$(Display $r) min; Threshold=$(Display $l)"
 if ($serverProfile.Is2025) { $e+="; KISA-derived duration>=60min; Microsoft Server 2025 security baseline example=15min (different baseline)" }
 if ($null -eq $d -or $null -eq $r -or $null -eq $l) { Finding Manual $e '두 기간 60분 이상 및 잠금 활성화 확인.' }
 elseif ($d -le 0 -and $l -gt 0 -and $r -ge 60) { Finding Manual $e '무기한/관리자 해제 정책은 기관 승인 예외와 유효 설정 확인.' }
 else { Judge ($d -ge 60 -and $r -ge 60 -and $l -gt 0) $e '두 기간 60분 이상 및 계정 잠금 활성화.' }
}
