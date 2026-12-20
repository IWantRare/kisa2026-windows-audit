#requires -Version 5.1
# Pure platform classification. No system access or writes.
function Get-KisaServerProfile {
 [CmdletBinding()]
 param(
  [Parameter(Mandatory=$true)][string]$BuildNumber,
  [Parameter(Mandatory=$true)][int]$ProductType,
  [string]$InstallationType = ''
 )
 # Windows 11 24H2 has the same build number as Server 2025.
 # ProductType 3 is a non-DC Windows Server only.
 if ($ProductType -ne 3 -or $BuildNumber -notin @('20348','26100')) {
  throw "지원하지 않는 OS: Build=$BuildNumber, ProductType=$ProductType. Windows Server 2022(20348) 또는 2025(26100)의 독립/멤버 서버만 지원합니다. DC와 일반 Windows PC는 지원하지 않습니다."
 }
 $year = if ($BuildNumber -eq '26100') { 2025 } else { 2022 }
 $basis = if ($year -eq 2025) { 'KISA 2026 Windows 항목 기반 확장 적용(2025 공식 적용 범위 아님)' } else { 'KISA 2026 Windows 항목 기준(2022)' }
 [pscustomobject][ordered]@{
  Name = "Windows Server $year"
  Year = $year
  Is2025 = ($year -eq 2025)
  IsServerCore = ($InstallationType -eq 'Server Core')
  InstallationType = $InstallationType
  AssessmentBasis = $basis
 }
}
