# KISA 2026 Windows Server 2022 / 2025 점검 스크립트

버전: v1.2.0

## 적용 범위
- 원문: 「2026 주요정보통신기반시설 기술적 취약점 분석·평가 방법 상세가이드」
- KISA 게시일: 2025-12-24
- 공식 원문: https://www.kisa.or.kr/2060204/form?lang_type=KO&postSeq=22
- Chapter 02, Windows 서버, p.173~270, W-01~W-64.
- 대상: Windows Server 2022 (build 20348) 및 Windows Server 2025 (build 26100), 64-bit Windows PowerShell 5.1, 독립 또는 멤버 서버(ProductType 3). 도메인 컨트롤러 및 다른 Windows 버전은 실행을 제한한다(Windows 11도 build 26100일 수 있으므로 ProductType 확인).
- **2025는 KISA 2026 Windows 항목을 Microsoft 문서에 근거해 확장 적용한 호환 모드이며, KISA가 2025에 대해 공식 검증한 기준이라는 뜻이 아니다.** 결과에 대상 OS와 평가 기준을 표시한다.
- 로컬 서버 및 로컬 계정 기준 진단이다. 멤버 서버의 도메인 계정 정책, DC Kerberos 정책, 그룹 중첩 및 역할별 통제는 별도 검토가 필요하다.

KISA가 배포한 공식 실행 도구가 아니라 가이드 원문을 바탕으로 독립 작성한 초안이다. 기존 Git 스크립트의 원본이 제공되지 않아 기존 구현과의 차이 비교는 수행하지 않았다.

## 폴더 구조

```text
kisa2026-windows-audit/
├── Invoke-KisaAudit.ps1      # 전체/선택 항목 공통 실행기
├── checks/
│   ├── W-01.ps1
│   ├── W-02.ps1
│   ├── ...
│   └── W-64.ps1              # 모든 항목의 실제 점검 로직을 개별 파일에 분리
├── lib/
│   └── Platform.ps1         # OS별 실행 프로필
├── tests/
│   └── Test-Structure.ps1    # PowerShell 문법 및 파일 구성 검사
├── .gitignore
└── README.md
```

**개별 PS1 파일만 다른 위치에 복사하면 실행되지 않습니다.** 공통 실행기와 checks 폴더를 포함한 프로젝트 전체를 서버에 복사하십시오. 개별 파일은 공통 실행기를 통해 해당 항목만 점검합니다.

## 실행

1. 프로젝트 ZIP을 압축 해제하고 전체 폴더를 테스트 서버에 복사한다.
2. Windows PowerShell 5.1(64비트)을 **관리자 권한**으로 실행한다.
3. 프로젝트 폴더로 이동한다. 
   ```powershell
   cd C:\Temp\kisa2026-windows-audit
   ```
4. 실행하기 전 문법 검사(설정 변경 없음):
   ```powershell
   .\tests\Test-Structure.ps1
   ```
5. 전체 점검:
   ```powershell
   .\Invoke-KisaAudit.ps1
   ```
6. 항목별 실행:
   ```powershell
   .\checks\W-09.ps1
   .\checks\W-54.ps1
   ```
7. 한 번의 실행에서 여러 항목 선택:
   ```powershell
   .\Invoke-KisaAudit.ps1 -Items 9,15,36,47,54,55
   ```
8. 별도 결과 저장 위치:
   ```powershell
   .\Invoke-KisaAudit.ps1 -OutputDirectory C:\Temp\AuditResults
   .\checks\W-09.ps1 -ReportRoot C:\Temp\AuditResults
   ```

실행 정책 또는 조직 보안 제품에서 차단하면 관리자 승인 정책을 먼저 확인한다. 영구적으로 실행 정책을 변경하지 않는다.

## 리포트
기본적으로 프로젝트 내 `results/` 폴더에 호스트명/시간/고유값으로 진단 폴더를 새로 만든다. 개별 실행도 새 폴더를 생성한다(기존 결과 덮어쓰기 없음).
- `items/W-01.txt` ~ `items/W-64.txt`: 개별 항목 판정, 실제 근거, 원문 페이지 및 확인 기준. 해당 항목 종료 즉시 저장한다.
- KISA2026_result.txt: 항목별 상세 내역 및 판정 기준
- KISA2026_result.csv: 엑셀 필터 및 점검표 전사
- KISA2026_result.json: 자동화/분석 연동
- KISA2026_result.html: 브라우저 조회용
- auditpol_effective.csv: W-40 유효 감사 정책
- scheduled_tasks_inventory.csv: W-37 작업 목록(실행 인수 제외)
- startup_inventory.csv, automatic_services_inventory.csv: W-62 점검 증적

각 결과에 해당 W 코드, 중요도, 원문 상세 시작 페이지, 점검명, 판정, 설정 근거와 후속 확인 기준이 있다. v1.2.0부터 Platform 및 AssessmentBasis를 CSV/JSON 및 TXT/HTML 결과에 포함한다.

| 상태 | 의미 |
|---|---|
| Good | 수집한 증적이 적용한 점검 기준을 충족 |
| Vulnerable | 명시적인 기준 미충족 |
| Manual | 운영상 필요성, 유효 정책, 외부 최신 상태 또는 예외 판단 필요 |
| N/A | 대상 역할/서비스가 없는 것으로 확인된 범위에서 미적용 |
| Error | 수집 실패/권한/모듈/해석 오류. 양호 아님 |

Manual, N/A, Error를 Good에 합산하지 않는다. 서비스/포트 점검에서 미탐지되더라도 타사 앱이나 비표준 포트가 운영 중인지 확인해야 한다. 결과의 Good은 전체 보안 수준이나 실제 보호 효과를 보증하는 것이 아니다.

## 원문과 구현상 주의 사항
- W-04: 잠금 임계값 1~5 (0은 잠금 안 함).
- W-08: 잠금 및 초기화 기간 60분 이상. 무기한 잠금은 운영상 예외 확인.
- W-09: 가이드 p.187~188 예시 기반 복잡성, 기억 4개 이상, 최소 8자, 최소 사용 1일 이상, 최대 90일 이하. 실제 기존 암호를 읽거나 검증하지 않는다.
- W-15: ForceKeyProtection은 Cryptography 정책의 값 2를 확인한다.
- W-18: 서비스 후보 목록을 조회하지만 시스템 역할이 없으면 필요/불필요를 확정할 수 없으므로 실행 후보는 수동 검토한다. CryptSvc, DNS Client, Windows Update 등 운영 필수 서비스의 일괄 중지를 권하지 않는다.
- W-27/38/39: 최신 OS 빌드/누적 패치/백신 상태 및 조직 절차는 실시간 최신값 또는 승인 증적과 비교해야 한다. 결과가 인터넷 접속에 의존하지 않게 설계했다.
- W-36: RDP 유휴 제한 확인. 컴퓨터 GPO가 없으면 리스너/세션 컬렉션/사용자 정책으로 추가 확인.
- W-40: 고급 감사 정책은 auditpol 증적을 사용한다. 단순 로컬 보안 정책 값이 유효 정책을 대표하지 않는 경우 수동 확인.
- W-42: PDF 본문의 기준은 10,240KB 이상 및 90일 보존/덮어쓰기 관련 설정이다. 본문 조치 수치에 오기가 있고 현대 EVTX는 날짜 지정 방식이 달라 크기 부족만 자동 취약, 보존은 수동 확인한다.
- W-47: 목록(p.175)에는 중요도 상, 상세(p.244)에는 하로 불일치하여 상/하로 표기한다. 로드된 사용자 프로필의 화면 보호기 정책을 확인하고 미로드/신규 계정은 별도 확인한다.
- W-54: PDF p.255의 값 비교에 더해 Microsoft가 명시한 NoNameReleaseOnDemand의 NetBT 경로와 PDF에 기재된 TCP/IP 경로를 함께 조회한다. 나머지 레거시 TCP/IP 설정도 최신 서버에서 실제 적용/지원되는지 확인이 필요하며, 단순 값 일치가 DoS 방어 성공을 의미하지 않는다.
- W-55: 장치 정책 레지스트리의 AddPrinterDrivers=1을 확인. 최신 Point and Print 추가 통제는 별도 검토.
- W-63: 도메인 가입 전 골든 이미지에서는 N/A. 가입 이후 실제 도메인 Kerberos 정책 확인.
- W-64: ActiveStore의 도메인/공용/개인 3개 방화벽 프로필 및 서비스 상태 점검.

## Windows Server 2025 호환 적용 사항

| 항목 | 2025 분기 처리 |
|---|---|
| W-08 | KISA 기준 60분을 유지한다. Microsoft 2025 보안 기준선의 15분 설정은 별도 기준이며 동일한 것으로 취급하지 않는다. |
| W-23 / W-56 | SMB의 실제 inbound/outbound 서명 요구 여부와 클라이언트 게스트 로그온 허용값을 추가 증적에 기록한다. 기본값을 가정하거나 KISA 세션/익명접근 기준과 동일하게 평가하지 않는다. |
| W-26 / W-27 / W-34 | 실제 OS 이름/빌드에 맞춰 출력하고 패치는 해당 버전 릴리스 정보와 대조한다. |
| W-28 | RDP 사용 시 TLS 1.0/1.1의 Schannel 서버 명시 설정을 추가로 조회한다. KISA 암호화 수준 기준은 유지한다. 2025에서 기본적으로 꺼진 구형 TLS의 레지스트리 미정의를 취약으로 간주하지 않는다. |
| W-33 | 기본 SMTP 서버 기능은 2025에서 제거되었지만 실제 표준 포트의 리스너와 타사 서비스 여부를 확인한다. |
| W-47 | Server Core는 화면보호기 직접 적용 여부 및 대체 잠금 정책을 수동 확인한다. |
| W-54 | 레거시 DoS 관련 값을 수집하되, 2025에서의 실제 지원/효과를 확인하지 못한 상태로 양호·취약을 단정하지 않는다. |
| W-55 | 기존 프린터 설치 정책과 최신 Point and Print 관리자 제한 설정을 함께 확인한다. 명시적 제한 해제는 2025 확장 기준 취약으로 표시한다. |
| W-59 | 2025에서 NTLMv1 프로토콜이 제거되었으므로 명시적 NTLMv2 수준이 없거나 레거시 값인 경우 수동 확인한다. NTLMv2가 여전히 사용 가능한 점과 실제 인증 정책은 별도 검토한다. |

Windows Server 2022의 기존 분기별 판정 기준은 유지한다. 나머지 항목은 KISA 원문 기준 및 기존 로컬 증적 수집을 사용하며, Windows Server 2025의 모든 보안 기능에 대한 종합 점검을 보장하지 않는다.

## 안전 / 검증 수준
- 읽기 전용 진단이다. 레지스트리 설정, 계정, 서비스, 방화벽, 원격 접속 설정을 변경하지 않는다.
- 보고서 및 secedit 정책 내보내기 임시 파일만 로컬에 작성한다. 임시 파일은 해당 실행에서 생성한 고유 디렉터리만 삭제한다.
- 비밀번호, SAM 파일 내용, 개인키, SNMP 커뮤니티 문자열 원문, 작업 실행 인수는 보고서에 기록하지 않는다.
- 호스트명, 로컬 계정명, SID, 공유명, 설정값 및 내부 서비스 정보가 포함될 수 있으므로 결과는 사내 승인 경로로만 공유한다.
- 작성 환경은 Linux였으므로, 파일 분리 과정에서 64개 항목을 원본과 대조하고 항목/번호/페이지 매핑 및 정적 검토를 실시했다. 초기 v1.1의 PowerShell 문법 검사 통과는 사용자 환경에서 확인했다. 작성 환경에는 PowerShell이 없어 v1.2의 PowerShell 문법 검사 및 Windows Server 2022/2025 VM 실행 검증은 아직 하지 못했다. 테스트 서버에서 포함된 문법 검사와 개별/전체 실행 검증을 수행한다. 반드시 테스트 VM에서 먼저 실행하고 Error 및 Manual을 검토한 뒤 운영 적용한다.

## 참고
- KISA 원문: 위 공식 페이지, 2026판 Chapter 02.
- Microsoft secedit /export: https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/secedit-export
- Microsoft SMB server configuration: https://learn.microsoft.com/en-us/powershell/module/smbshare/get-smbserverconfiguration
- Microsoft NoNameReleaseOnDemand 레지스트리 위치 참고: https://learn.microsoft.com/en-us/security-updates/securitybulletins/2000/ms00-047
- Windows Server 2025 제거/사용 중단 기능: https://learn.microsoft.com/en-us/windows-server/get-started/removed-deprecated-features-windows-server-2025
- Windows Server 2025 새로운 기능: https://learn.microsoft.com/en-us/windows-server/get-started/whats-new-windows-server-2025
- Microsoft 서버 2025 보안 기준선: https://learn.microsoft.com/en-us/windows-server/security/osconfig/osconfig-how-to-configure-security-baselines
- SMB 서명: https://learn.microsoft.com/en-us/windows-server/storage/file-server/smb-signing
- TLS 1.0/1.1 지원: https://learn.microsoft.com/en-us/windows/win32/secauthn/tls-10-11-deprecation-in-windows
- Point and Print: https://support.microsoft.com/help/5005652
- Windows Server 2022/2025 릴리스 정보: https://learn.microsoft.com/en-us/windows/release-health/windows-server-release-info


## GitHub에 올리기 (처음 사용하는 경우)

Git은 소스 변경 이력을 저장하는 도구이고, GitHub는 저장소를 온라인에서 공유·관리하는 서비스입니다. 
업무 환경과 관련된 도구이므로 저장소는 비공개(Private)를 권장합니다. 회사 고객사 정보, 실제 서버 진단 결과 및 자격증명은 절대 업로드하지 마십시오.

### 방법 A: GitHub 웹사이트 (설치 필요 없음)

1. GitHub(https://github.com/) 계정에 로그인합니다.
2. https://github.com/new 에서 새 Repository를 만듭니다.
3. 이름에 `kisa2026-windows-audit`를 기입하고 **Private**을 선택합니다.
4. 새 저장소의 uploading an existing file 또는 Add file > Upload files 화면을 엽니다.
5. ZIP을 **압축 해제한** 뒤, `Invoke-KisaAudit.ps1`, `README.md`, `.gitignore`, `.gitattributes`, `checks`, `lib`, `tests`를 업로드합니다(폴더 구조 그대로). 실제 `results` 폴더는 업로드하지 않습니다.
6. Commit changes를 누르면 소스 저장소에 변경 이력이 남습니다.

### 방법 B: Git CLI (Git 설치 이후)

빈 Private 저장소를 먼저 만든 다음, 실제 저장소 주소에 맞춰 실행합니다.

```powershell
git init -b main
git add .gitignore .gitattributes README.md Invoke-KisaAudit.ps1 checks lib tests
git status
git commit -m "Add KISA 2026 Windows Server audit checks"
git remote add origin https://github.com/YOUR_ID/kisa2026-windows-audit.git
git push -u origin main
```

GitHub 인증은 브라우저 또는 공식 Git Credential Manager를 이용합니다. 비밀번호나 개인 액세스 토큰을 채팅에 붙여넣거나 코드에 저장하면 안 됩니다. 기본 결과 폴더와 진단 결과 파일은 `.gitignore`에 등록되어 있지만, 커밋 전에 `git status`로 실제 고객 정보가 포함되지 않았는지 반드시 확인하십시오.

이미 존재하는 저장소에 반영할 때는 기존 내용을 덮어쓰지 말고 브랜치를 만들어 변경을 검토하십시오.
