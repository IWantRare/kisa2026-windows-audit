#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-16 공유 권한 및 사용자 그룹 설정 (KISA 2026, p.197)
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
 & $entry -Items 16 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 16 {
 $shares=@(Get-SmbShare | Where-Object { -not $_.Special -and $_.Name -notmatch '^(ADMIN\$|IPC\$|[A-Z]\$)$' })
 $bad=@()
 foreach ($s in $shares) {
  $a=if ($s.ScopeName -and $s.ScopeName -ne '*') { @(Get-SmbShareAccess -Name $s.Name -ScopeName $s.ScopeName) } else { @(Get-SmbShareAccess -Name $s.Name) }
  foreach ($ace in $a) { if ($ace.AccessControlType -eq 'Allow' -and (SidOf $ace.AccountName) -eq $everyone) { $bad += $s.Name } }
 }
 Judge ($bad.Count -eq 0) "normal share count=$($shares.Count); Everyone allow=$($bad -join ', ')" '일반 SMB 공유에서 Everyone 허용 제거 여부 및 필요 계정 검토.'
}
