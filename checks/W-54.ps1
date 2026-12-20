#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-54 Dos 공격 방어 레지스트리 설정 (KISA 2026, p.255)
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
 & $entry -Items 54 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 54 {
 $names=@('SynAttackProtect','EnableDeadGWDetect','KeepAliveTime')
 $v=@{};foreach($n in $names){$v[$n]=Val $tcp $n}
 $actual=Val 'HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters' 'NoNameReleaseOnDemand'
 $pdfPath=Val $tcp 'NoNameReleaseOnDemand'
 $e=($names|ForEach-Object {"$_=$(Display $v[$_])"}) -join '; '
 $e+="; NoNameReleaseOnDemand(NetBT)=$(Display $actual); (TCPIP, PDF path)=$(Display $pdfPath)"
 if ($serverProfile.Is2025) {
  return (Finding Manual $e 'KISA 원문 p255의 레거시 레지스트리 증적. Server 2025에 대한 각 값의 실제 지원/효과와 대체 통제 확인이 필요하며, 값의 존재/미존재만으로 DoS 방어 양호/취약을 확정하지 않음.')
 }
 $first3=($null -ne $v.SynAttackProtect -and [long]$v.SynAttackProtect -ge 1 -and $null -ne $v.EnableDeadGWDetect -and [long]$v.EnableDeadGWDetect -eq 0 -and $null -ne $v.KeepAliveTime -and [long]$v.KeepAliveTime -eq 300000)
 if (-not $first3) {Finding Vulnerable $e '원문 p255 명시값 미충족. 최신 TCP/IP 스택에서 레거시 값 지원 및 대체 통제 검토.'}
 elseif ($null -ne $actual -and [long]$actual -eq 1) {Finding Good $e '명시값 충족(네 번째는 Microsoft NetBT 경로). 이는 설정값 비교이며 실제 DoS 방어 효과를 보증하지 않음.'}
 elseif ($null -ne $pdfPath -and [long]$pdfPath -eq 1) {Finding Manual $e 'PDF에 기재된 Tcpip 경로만 존재. Microsoft 문서의 NetBT 실제 경로 확인.'}
 else {Finding Vulnerable $e 'NoNameReleaseOnDemand 목표 미충족. 최신 OS 적용 가능성 및 예외 확인.'}
}
