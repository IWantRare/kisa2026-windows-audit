#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  W-61 파일 및 디렉토리 보호 (KISA 2026, p.267)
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
 & $entry -Items 61 -OutputDirectory $ReportRoot
 return
}
# Internal: 공통 실행기에서 호출. 이 매개변수는 직접 지정하지 마십시오.
AuditRun 61 {
 $a=@(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3')
 $e=($a|ForEach-Object {"$($_.DeviceID):$($_.FileSystem)"}) -join '; '
 if (@($a|Where-Object FileSystem -Match '^FAT|^exFAT$').Count) {Finding Vulnerable $e '고정 데이터 볼륨 FAT 계열 존재. 운영 영향 검토.'}
 elseif (-not $a.Count -or @($a|Where-Object FileSystem -NE 'NTFS').Count) {Finding Manual $e 'ReFS 등 또는 미확인 볼륨. 파일 ACL/업무 목적과 기관 기준 확인.'}
 else {Finding Good $e '드라이브 문자가 있는 고정 볼륨 NTFS 확인. EFI/복구/미탑재 데이터 볼륨은 별도 검토.'}
}
