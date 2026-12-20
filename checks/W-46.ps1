#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-46 SAM 파일 접근 통제 설정 (KISA 2026, p.243)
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
 & $entry -Items 46 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 46 {
 $path="$env:SystemRoot\System32\config\SAM"
 $acl=Get-Acl -LiteralPath $path
 $bad=@();$good=@()
 foreach($a in $acl.Access){
  if ($a.AccessControlType -eq 'Allow') {
   $sid=SidOf $a.IdentityReference
   if ($sid -notin @($administrators,$system)) {$bad+=$sid}
   elseif (($a.FileSystemRights -band [System.Security.AccessControl.FileSystemRights]::FullControl) -eq [System.Security.AccessControl.FileSystemRights]::FullControl){$good+=$sid}
  }
 }
 Judge ($bad.Count -eq 0 -and $administrators -in $good -and $system -in $good) "SAM full-control SIDs=$($good -join ', '); extra allow SIDs=$($bad -join ', ')" 'SAM ACL만 점검(내용 읽지 않음). 변경 전 Windows 운영 권한과 영향 검토.'
}
