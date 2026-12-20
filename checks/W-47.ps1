#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-47 화면 보호기 설정 (KISA 2026, p.244)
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
 & $entry -Items 47 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 47 {
 if ($serverProfile.Is2025 -and $serverProfile.IsServerCore) {
  $machine=Val $sys 'InactivityTimeoutSecs'
  return (Finding Manual "Server Core; machine inactivity=$(Display $machine) sec" 'GUI 화면보호기 기준 직접 적용 여부와 콘솔/RDP 세션 잠금, 조직의 대체 통제를 확인. 잠금 설정만으로 양호 처리하지 않음.')
 }
 $profiles=@(Get-CimInstance Win32_UserProfile | Where-Object {-not $_.Special})
 $ids=@($profiles | Where-Object Loaded)
 $e=@(); $bad=0; $verified=0
 foreach($p in $ids){
  $base="Registry::HKEY_USERS\$($p.SID)\Software\Policies\Microsoft\Windows\Control Panel\Desktop"
  $fallback="Registry::HKEY_USERS\$($p.SID)\Control Panel\Desktop"
  $v=@{}
  foreach($n in @('ScreenSaveActive','ScreenSaverIsSecure','ScreenSaveTimeOut','SCRNSAVE.EXE')){
   $v[$n]=Val $base $n; if($null -eq $v[$n]){$v[$n]=Val $fallback $n}
  }
  $timeout=$v.ScreenSaveTimeOut
  if (($null -ne $v.ScreenSaveActive -and [string]$v.ScreenSaveActive -eq '0') -or ($null -ne $v.ScreenSaverIsSecure -and [string]$v.ScreenSaverIsSecure -eq '0') -or ($null -ne $timeout -and ([long]$timeout -le 0 -or [long]$timeout -gt 600))) { $bad++ }
  elseif ([string]$v.ScreenSaveActive -eq '1' -and [string]$v.ScreenSaverIsSecure -eq '1' -and $null -ne $timeout -and [long]$timeout -gt 0 -and [long]$timeout -le 600 -and -not [string]::IsNullOrWhiteSpace([string]$v['SCRNSAVE.EXE'])) {$verified++}
  $e+="SID=$($p.SID):Active=$(Display $v.ScreenSaveActive),Secure=$(Display $v.ScreenSaverIsSecure),Timeout=$(Display $timeout),screenSaverConfigured=$(-not [string]::IsNullOrWhiteSpace([string]$v['SCRNSAVE.EXE']))"
 }
 $machine=Val $sys 'InactivityTimeoutSecs'
 $eText="$($e -join '; '); loaded=$($ids.Count)/$($profiles.Count); machine inactivity=$(Display $machine) sec"
 $review='모든 사용자 화면보호기 활성/암호 요구/600초 이하 확인. 미로드/신규 프로필·머신 잠금 별도 검토. 원문 목록 상/상세 하 불일치.'
 if ($bad -gt 0) {Finding Vulnerable $eText $review}
 elseif ($profiles.Count -gt 0 -and $verified -eq $profiles.Count) {Finding Good $eText $review}
 else {Finding Manual $eText $review}
}
