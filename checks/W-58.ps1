#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-58 사용자별 홈 디렉터리 권한 설정 (KISA 2026, p.261)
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
 & $entry -Items 58 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 58 {
 $all=@(Get-CimInstance Win32_UserProfile -Filter 'Special=False')
 $a=@($all | Where-Object {$_.LocalPath -and (Test-Path -LiteralPath $_.LocalPath)})
 if (-not $a.Count -or $a.Count -ne $all.Count) {Finding Manual "accessible local profiles=$($a.Count)/$($all.Count)" '실제 사용자 홈 디렉터리 존재 여부 및 접근 권한 확인.'}
 else {
  $bad=@();foreach($p in $a){if(AllowsEveryone $p.LocalPath){$bad+=$p.SID}}
  Judge ($bad.Count -eq 0) "local profile count=$($a.Count); Everyone allow SID=$($bad -join ', ')" '로컬 사용자 프로필 ACL 기준. AD/네트워크 홈 디렉터리는 별도 확인.'
 }
}
