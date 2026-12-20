#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
  KISA 2026 Windows Server 2022 / 2025 (W-01~W-64) read-only assessment.
.DESCRIPTION
  Independent implementation from KISA 2026 상세가이드, 2025-12-24, Chapter 02.
  Supports 64-bit Windows PowerShell 5.1 on Windows Server 2022 / 2025 (non-DC).
  Server 2025 is a KISA-derived compatibility extension, not an official KISA 2025 baseline.
  Writes local reports only; no settings, accounts, services or firewall changes.
  Good is evidence-based, Manual means human confirmation, Error means probe failure.
.PARAMETER OutputDirectory
  Parent folder for the timestamped report folder (default repository results folder).
.PARAMETER Items
  Optional W item numbers, e.g. -Items 9,15,54. Default all 64.
#>
[CmdletBinding()]
param(
 [string]$OutputDirectory = (Join-Path $PSScriptRoot 'results'),
 [ValidateRange(1,64)][int[]]$Items = (1..64)
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repoRoot = $PSScriptRoot
if (-not [Environment]::Is64BitProcess) { throw '64-bit Windows PowerShell 5.1에서 실행하십시오.' }
$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
. (Join-Path (Join-Path $repoRoot 'lib') 'Platform.ps1')
$serverProfile = Get-KisaServerProfile -BuildNumber ([string]$os.BuildNumber) -ProductType ([int]$os.ProductType) -InstallationType ([string]$cv.InstallationType)
if ($serverProfile.Is2025) {
 Write-Host 'Windows Server 2025: KISA 2026 항목 확장 적용. 일부 구형 정책은 수동 확인으로 구분됩니다.' -ForegroundColor Yellow
}
$started = Get-Date
New-Item -Path $OutputDirectory -ItemType Directory -Force | Out-Null
$folder = Join-Path $OutputDirectory ('KISA2026_{0}_{1}_{2}' -f $env:COMPUTERNAME,$started.ToString('yyyyMMdd_HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,6)))
New-Item -Path $folder -ItemType Directory -Force | Out-Null
$itemFolder = Join-Path $folder 'items'
New-Item -Path $itemFolder -ItemType Directory -Force | Out-Null
$script:Results = New-Object 'System.Collections.Generic.List[object]'
$script:Selected = @($Items | Sort-Object -Unique)
$script:Meta = @{}
@'
1|상|177|Administrator 계정 이름 변경 등 보안성 강화
2|상|178|Guest 계정 비활성화
3|상|179|불필요한 계정 제거
4|상|180|계정 잠금 임계값 설정
5|상|181|해독 가능한 암호화를 사용하여 암호 저장 해제
6|상|182|관리자 그룹에 최소한의 사용자 포함
7|중|184|Everyone 사용 권한을 익명 사용자에 적용
8|중|185|계정 잠금 기간 설정
9|상|187|비밀번호 관리 정책 설정
10|중|189|마지막 사용자 이름 표시 안 함
11|중|191|로컬 로그온 허용
12|중|192|익명 SID/이름 변환 허용 해제
13|중|193|콘솔 로그온 시 로컬 계정에서 빈 암호 사용 제한
14|중|194|원격터미널 접속 가능한 사용자 그룹 제한
15|상|196|사용자 개인키 사용 시 암호 입력
16|상|197|공유 권한 및 사용자 그룹 설정
17|상|198|하드디스크 기본 공유 제거
18|상|200|불필요한 서비스 제거
19|상|204|불필요한 IIS 서비스 구동 점검
20|상|205|NetBIOS 바인딩 서비스 구동 점검
21|상|207|암호화되지 않는 FTP 서비스 비활성화
22|상|208|FTP 디렉토리 접근권한 설정
23|상|210|공유 서비스에 대한 익명 접근 제한 설정
24|상|212|FTP 접근 제어 설정
25|상|214|DNS Zone Transfer 설정
26|상|216|RDS(Remote Data Services)제거
27|상|217|최신 Windows OS Build 버전 적용
28|중|218|터미널 서비스 암호화 수준 설정
29|중|220|불필요한 SNMP 서비스 구동 점검
30|중|221|SNMP Community String 복잡성 설정
31|중|222|SNMP Access Control 설정
32|중|223|DNS 서비스 구동 점검
33|하|225|HTTP/FTP/SMTP 배너 차단
34|중|228|Telnet 서비스 비활성화
35|중|229|불필요한 ODBC/OLE-DB 데이터 소스와 드라이브 제거
36|중|230|원격터미널 접속 타임아웃 설정
37|중|232|예약된 작업에 의심스러운 명령이 등록되어 있는지 점검
38|상|233|주기적 보안 패치 및 벤더 권고사항 적용
39|상|234|백신 프로그램 업데이트
40|중|235|정책에 따른 시스템 로깅 설정
41|중|237|NTP 및 시각 동기화 설정
42|하|239|이벤트 로그 관리 설정
43|중|240|이벤트 로그 파일 접근 통제 설정
44|상|241|원격으로 액세스할 수 있는 레지스트리 경로
45|상|242|백신 프로그램 설치
46|상|243|SAM 파일 접근 통제 설정
47|상/하|244|화면 보호기 설정
48|상|246|로그온하지 않고 시스템 종료 허용
49|상|248|원격 시스템에서 강제로 시스템 종료
50|상|249|보안 감사를 로그 할 수 없는 경우 즉시 시스템 종료
51|상|251|SAM 계정과 공유의 익명 열거 허용 안 함
52|상|253|Autologon 기능 제어
53|상|254|이동식 미디어 포맷 및 꺼내기 허용
54|중|255|Dos 공격 방어 레지스트리 설정
55|중|256|사용자가 프린터 드라이버를 설치할 수 없게 함
56|중|257|SMB 세션 중단 관리 설정
57|하|259|로그온 시 경고 메시지 설정
58|중|261|사용자별 홈 디렉터리 권한 설정
59|중|263|LAN Manager 인증 수준
60|중|265|보안 채널 데이터 디지털 암호화 또는 서명
61|중|267|파일 및 디렉토리 보호
62|중|268|시작 프로그램 목록 분석
63|중|269|도메인 컨트롤러-사용자의 시간 동기화
64|중|270|윈도우 방화벽 설정
'@ -split '\r?\n' | ForEach-Object {
 if ($_ -match '^\d+\|') { $p = $_ -split '\|',4; $script:Meta[[int]$p[0]] = $p }
}
$lsa = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'
$sys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
$smb = 'HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'
$tcp = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters'
$winlogon = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
$rdp = 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server'
$rdppol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
$rdptcp = "$rdp\WinStations\RDP-Tcp"
$snmp = 'HKLM:\SYSTEM\CurrentControlSet\Services\SNMP\Parameters'
$everyone = 'S-1-1-0'
$administrators = 'S-1-5-32-544'
$system = 'S-1-5-18'
function Finding([string]$Status,[string]$Evidence,[string]$Next) {
 [pscustomobject]@{Status=$Status;Evidence=$Evidence;Next=$Next}
}
function Judge([bool]$Pass,[string]$Evidence,[string]$Next) {
 if ($Pass) { Finding Good $Evidence $Next } else { Finding Vulnerable $Evidence $Next }
}
function Val([string]$Path,[string]$Name) {
 if (-not (Test-Path -LiteralPath $Path -ErrorAction Stop)) { return $null }
 $key = Get-Item -LiteralPath $Path -ErrorAction Stop
 if ($key.GetValueNames() -notcontains $Name) { return $null }
 # Read only the explicitly requested value, never entire sensitive key contents.
 return ,($key.GetValue($Name))
}
function Display($V) { if ($null -eq $V) { '<not set>' } else { ($V -join ', ') } }
function RegCheck([string]$Path,[string]$Name,$Expected,[string]$Next) {
 $v = Val $Path $Name
 $e = "$Name=$(Display $v); target=$Expected"
 if ($null -eq $v) { Finding Manual $e "$Next (미정의: 유효 정책 또는 OS 기본값 확인)" }
 else { Judge ([string]$v -eq [string]$Expected) $e $Next }
}
function SecMap {
 if ($null -ne $script:SecCache) { return $script:SecCache }
 $tmp = Join-Path ([IO.Path]::GetTempPath()) ('KISA26_'+[guid]::NewGuid().ToString('N'))
 New-Item -ItemType Directory -Path $tmp | Out-Null
 try {
  $cfg = Join-Path $tmp 'policy.inf'; $log = Join-Path $tmp 'secedit.log'
  $null = & "$env:SystemRoot\System32\secedit.exe" /export /mergedpolicy /cfg $cfg /areas SECURITYPOLICY USER_RIGHTS /log $log /quiet
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $cfg)) { throw "secedit export failed ($LASTEXITCODE)" }
  $m = @{}
  foreach ($line in (Get-Content -LiteralPath $cfg)) {
   if ($line -match '^\s*([^;\[=]+?)\s*=\s*(.*?)\s*$') { $m[$matches[1]] = $matches[2] }
  }
  if ($m.Count -eq 0) { throw 'Security policy export is empty' }
  $script:SecCache = $m
  return $m
 } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
function Policy([string]$Name) {
 $m = SecMap
 if (-not $m.ContainsKey($Name)) { return $null }
 return $m[$Name]
}
function IntPolicy([string]$Name) {
 $v = Policy $Name
 if ($null -eq $v) { return $null }
 return [int]$v
}
function PolCheck([string]$Name,[int]$Expected,[string]$Next) {
 $v=IntPolicy $Name
 if ($null -eq $v) { Finding Manual "$Name=<not set>" "$Next (유효 정책 확인)" }
 else { Judge ($v -eq $Expected) "$Name=$v; target=$Expected" $Next }
}
function Services {
 if ($null -eq $script:SvcCache) { $script:SvcCache = @(Get-CimInstance Win32_Service) }
 $script:SvcCache
}
function Service([string]$Name) { Services | Where-Object Name -eq $Name | Select-Object -First 1 }
function Running([string]$Name) { $s = Service $Name; return ($null -ne $s -and $s.State -eq 'Running') }
function ServiceInfo([string[]]$Names) {
 $a = @(Services | Where-Object { $Names -contains $_.Name } | ForEach-Object { "$($_.Name):$($_.State)/$($_.StartMode)" })
 if ($a.Count -eq 0) { 'not installed' } else { $a -join '; ' }
}
function Listening([int[]]$Ports,[switch]$Udp) {
 if ($Udp) { @(Get-NetUDPEndpoint | Where-Object { $Ports -contains $_.LocalPort }) }
 else { @(Get-NetTCPConnection -State Listen | Where-Object { $Ports -contains $_.LocalPort }) }
}
function FtpPresent {
 return ((Running 'FTPSVC') -or @(Listening @(21,990)).Count -gt 0)
}
function RdpAllowed {
 $policy = Val $rdppol 'fDenyTSConnections'
 if ($null -eq $policy) { $policy = Val $rdp 'fDenyTSConnections' }
 if ($null -eq $policy) { throw 'Unable to determine RDP policy' }
 return ([int]$policy -eq 0)
}
function SidOf($Account) {
 $a = ([string]$Account).Trim().TrimStart('*')
 if ($a -match '^S-\d-\d+(-\d+)+$') { return $a }
 return ([System.Security.Principal.NTAccount]::new($a)).Translate([System.Security.Principal.SecurityIdentifier]).Value
}
function SidList([string]$Raw) {
 if ([string]::IsNullOrWhiteSpace($Raw)) { return }
 foreach ($a in ($Raw -split ',')) { if ($a.Trim()) { SidOf $a } }
}
function AllowsEveryone([string]$Path) {
 $acl = Get-Acl -LiteralPath $Path
 foreach ($ace in $acl.Access) {
  if ($ace.AccessControlType -eq 'Allow' -and (SidOf $ace.IdentityReference) -eq $everyone) { return $true }
 }
 return $false
}
# Server 2025 supplementary SMB evidence. These fields do not replace KISA item criteria.
function Smb2025Evidence($ServerConfig) {
 $e = @()
 try {
  if ($null -eq $ServerConfig) { $ServerConfig = Get-SmbServerConfiguration }
  $e += "SMB inbound RequireSecuritySignature=$(Display $ServerConfig.RequireSecuritySignature)"
 } catch { $e += 'SMB inbound signing query unavailable' }
 try {
  $client = Get-SmbClientConfiguration
  $e += "SMB outbound RequireSecuritySignature=$(Display $client.RequireSecuritySignature)"
  $e += "SMB client EnableInsecureGuestLogons=$(Display $client.EnableInsecureGuestLogons)"
 } catch { $e += 'SMB client configuration query unavailable' }
 $e -join '; '
}
function AuditRun([int]$Num,[scriptblock]$Probe) {
 if ($script:Selected -notcontains $Num) { return }
 $m=$script:Meta[$Num]
 try {
  $output = @(& $Probe)
  if ($output.Count -ne 1 -or $output[0].Status -notin @('Good','Vulnerable','Manual','N/A','Error')) { throw 'Invalid result from check' }
  $f = $output[0]
 } catch {
  $f = Finding Error ("{0}: {1}" -f $_.Exception.GetType().Name,$_.Exception.Message) '수집 실패: 권한, 모듈, 대상 역할, 로그를 확인하고 다시 실행하십시오.'
 }
 $r = [pscustomobject][ordered]@{ID=('W-{0:D2}' -f $Num);Severity=$m[1];Page=[int]$m[2];Item=$m[3];Status=$f.Status;Evidence=$f.Evidence;Review=$f.Next;Platform=$serverProfile.Name;AssessmentBasis=$serverProfile.AssessmentBasis}
 $script:Results.Add($r)
 # Persist every item immediately, independent of the final combined report.
 $itemLines = @(
  "KISA 2026 $($serverProfile.Name) - 개별 항목 점검 결과",
  "서버: $($env:COMPUTERNAME)",
  "OS: $($os.Caption) Build $($os.BuildNumber).$($cv.UBR)",
  "설치 유형: $($serverProfile.InstallationType)",
  "평가 기준: $($serverProfile.AssessmentBasis)",
  "점검 시각: $((Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz'))",
  "항목: $($r.ID) - $($r.Item)",
  "중요도: $($r.Severity) | 원문: p.$($r.Page)",
  "결과: $($r.Status)",
  '',
  "근거: $($r.Evidence)",
  '',
  "확인/조치 기준: $($r.Review)",
  '',
  'Good=양호 / Vulnerable=취약 / Manual=수동확인 / N/A=해당없음 / Error=수집실패',
  'Manual/N/A/Error는 Good으로 간주하지 않습니다.'
 )
 $itemLines | Set-Content -LiteralPath (Join-Path $itemFolder ($r.ID + '.txt')) -Encoding UTF8
 $color = switch ($r.Status) { Good {'Green'} Vulnerable {'Red'} Manual {'Yellow'} 'N/A' {'Gray'} Error {'Magenta'} }
 Write-Host ("[{0}] {1} {2} - {3}" -f $r.Status,$r.ID,$r.Item,$r.Evidence) -ForegroundColor $color
}
Write-Host "KISA 2026 | $($env:COMPUTERNAME) | $($os.Caption) | Build $($os.BuildNumber).$($cv.UBR) | domain=$($cs.PartOfDomain)" -ForegroundColor Cyan
foreach ($num in $script:Selected) {
 $checkPath = Join-Path (Join-Path $repoRoot 'checks') ('W-{0:D2}.ps1' -f $num)
 if (-not (Test-Path -LiteralPath $checkPath)) {
  AuditRun $num { Finding Error "Check file missing: $checkPath" '프로젝트의 checks 폴더 및 해당 파일 확인.' }
  continue
 }
 # Explicit internal dispatch; each child also works as a user-facing standalone entry.
 . $checkPath -Internal
}
if ($script:Results.Count -ne $script:Selected.Count) {throw 'Check coverage assertion failed'}
$counts=[ordered]@{}
foreach($status in @('Good','Vulnerable','Manual','N/A','Error')){$counts[$status]=@($script:Results|Where-Object Status -EQ $status).Count}
$summary=($counts.Keys | ForEach-Object {"$_=$($counts[$_])"}) -join ' | '
$meta=[ordered]@{ScriptVersion='1.2.0';Guide='KISA 2026 Chapter 02, 2025-12-24';Source='https://www.kisa.or.kr/2060204/form?lang_type=KO&postSeq=22';Host=$env:COMPUTERNAME;OS=$os.Caption;Build="$($os.BuildNumber).$($cv.UBR)";DomainJoined=$cs.PartOfDomain;Started=$started.ToString('o');Completed=(Get-Date).ToString('o');Counts=$counts;Scope="Non-DC $($serverProfile.Name); local host/local accounts only; domain account policy separate";Platform=$serverProfile.Name;InstallationType=$serverProfile.InstallationType;AssessmentBasis=$serverProfile.AssessmentBasis;Results=@($script:Results.ToArray())}
$script:Results | Export-Csv -LiteralPath (Join-Path $folder 'KISA2026_result.csv') -NoTypeInformation -Encoding UTF8
$meta | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $folder 'KISA2026_result.json') -Encoding UTF8
$lines=@("KISA 2026 Windows Server audit","Host: $($env:COMPUTERNAME)","OS: $($os.Caption) Build $($os.BuildNumber).$($cv.UBR)","Installation type: $($serverProfile.InstallationType)","평가 기준: $($serverProfile.AssessmentBasis)","$summary",'Good=양호 / Vulnerable=취약 / Manual=수동확인 / N/A=해당없음 / Error=실패','Manual, N/A 및 Error는 자동 양호가 아님.','')
foreach($r in $script:Results){$lines+=@("[$($r.Status)] $($r.ID) ($($r.Severity), p.$($r.Page)) $($r.Item)","  근거: $($r.Evidence)","  확인/조치 기준: $($r.Review)",'')}
$lines | Set-Content -LiteralPath (Join-Path $folder 'KISA2026_result.txt') -Encoding UTF8
$head=@'
<meta charset="utf-8">
<style>
body{font:14px 'Malgun Gothic',sans-serif;color:#1e293b;margin:32px}
h1{font-size:24px} table{border-collapse:collapse;width:100%;table-layout:auto}
th{background:#172b4d;color:white;text-align:left} td,th{border:1px solid #dbe3ed;padding:8px;vertical-align:top;overflow-wrap:anywhere}
tr:nth-child(even){background:#f3f6fa} p{line-height:1.65}
</style>
'@
$pre="<h1>KISA 2026 $($serverProfile.Name) 진단</h1><p>$([System.Net.WebUtility]::HtmlEncode($env:COMPUTERNAME)) | $($os.BuildNumber).$($cv.UBR) | $summary</p><p>$($serverProfile.AssessmentBasis)</p><p>Manual/N/A/Error는 자동 양호가 아닙니다. 점검 결과 및 증적은 내부용으로 취급하십시오.</p>"
$script:Results | ConvertTo-Html -Title 'KISA 2026 Audit' -Head $head -PreContent $pre | Set-Content -LiteralPath (Join-Path $folder 'KISA2026_result.html') -Encoding UTF8
Write-Host ""
Write-Host $summary -ForegroundColor Cyan
Write-Host "Report: $folder" -ForegroundColor Cyan
Write-Host "Per-item TXT: $itemFolder" -ForegroundColor Cyan
