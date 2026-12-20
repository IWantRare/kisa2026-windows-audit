#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-23 공유 서비스에 대한 익명 접근 제한 설정 (KISA 2026, p.210)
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
 & $entry -Items 23 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 23 {
 $other = (FtpPresent) -or (Running 'NfsService') -or (Running 'TFTPD') -or @(Listening @(69,2049) -Udp).Count -gt 0 -or @(Listening @(2049)).Count -gt 0
 if (-not (Running 'LanmanServer') -and -not $other) { Finding Good 'No standard SMB/FTP/NFS/TFTP service detected' '비표준 공유 서비스 별도 확인.' }
 elseif ($other) { Finding Manual 'FTP/NFS/TFTP candidate detected' 'SMB null session 및 각 파일 공유 익명 인증 정책을 검토.' }
 else {
  $v=Val $smb 'RestrictNullSessAccess'
  $conf=Get-SmbServerConfiguration
  $ns=@($conf.NullSessionShares | Where-Object {$_}); $np=@($conf.NullSessionPipes | Where-Object {$_})
  $extra=if ($serverProfile.Is2025) { "; $(Smb2025Evidence $conf)" } else { "" }
  if ($null -ne $v -and [int]$v -eq 0) { Finding Vulnerable "RestrictNullSessAccess=0$extra" 'SMB 익명 접근 제한 정책 검토.' }
  elseif ($null -ne $v -and [int]$v -eq 1 -and $ns.Count -eq 0 -and $np.Count -eq 0) { Finding Good "RestrictNullSessAccess=1; no null session exceptions$extra" 'SMB null session 기준; 다른 공유 프로토콜/게스트 매핑 확인.' }
  else { Finding Manual "RestrictNullSessAccess=$(Display $v); exception share count=$($ns.Count); pipe count=$($np.Count)$extra" '익명 접근 허용 대상과 유효 정책 검토.' }
 }
}
