# Claude Enterprise 파트너 엔지니어 실행 가이드

> 이 문서는 파트너 엔지니어가 고객사에 Claude Enterprise를 구축할 때,
> 별도 문서를 찾아보지 않고 이 파일만 보고 작업을 완료할 수 있도록 작성되었습니다.

---

## 1. 사전 수집 체크리스트 (고객에게 받을 것)

프로젝트 착수 전 아래 정보를 고객에게 요청하세요. 빠진 항목이 있으면 작업이 막힙니다.

### 1.1 필수 수집 항목

| # | 항목 | 예시 | 확인 |
|---|------|------|:---:|
| 1 | 회사 이메일 도메인 | `@company.com` | ☐ |
| 2 | IdP(인증 시스템) 종류 | Okta / Azure AD / Google Workspace / OneLogin | ☐ |
| 3 | IdP 관리자 연락처 | IT팀 담당자 이메일 | ☐ |
| 4 | 예상 사용자 수 | 200명 | ☐ |
| 5 | Claude Code 필요 여부 | 개발팀 50명에게 필요 | ☐ |
| 6 | 연결할 외부 도구 | Google Drive, GitHub, Slack | ☐ |
| 7 | 보안 요건 | IP 제한, HIPAA, DLP 연동 여부 | ☐ |
| 8 | 데이터 보존 기간 요건 | 90일 / 1년 / 무기한 | ☐ |
| 9 | Primary Owner 될 사람 | admin@company.com | ☐ |
| 10 | 결제 담당자 | finance@company.com | ☐ |

### 1.2 IdP별 추가 수집

**Okta 사용 시:**
- Okta 도메인 URL (예: `company.okta.com`)
- Okta 관리자 계정 접근 가능한 담당자

**Azure AD (Entra ID) 사용 시:**
- Azure AD Tenant ID
- Azure 전역 관리자 또는 앱 등록 권한자

**Google Workspace 사용 시:**
- Google Workspace Super Admin 연락처

---

## 2. 환경 구성 작업 (Day 1~3)

### 2.1 워크스페이스 생성 및 Primary Owner 설정

1. https://claude.ai 접속 → Enterprise 플랜 구매 완료 (영업팀 협의 후)
2. Primary Owner로 지정된 고객 담당자가 최초 로그인
3. **Settings > Organization** 에서 조직 이름 설정

**확인 방법:** Settings > Organization에 회사명이 표시되면 성공

---

### 2.2 SSO 설정

#### Okta 기준 설정 절차

**Claude 측 작업:**
1. Settings > Security > Single Sign-On 이동
2. "Configure SSO" 클릭
3. 아래 값을 메모:
   - **ACS URL** (Assertion Consumer Service URL)
   - **Entity ID** (SP Entity ID)

**Okta 측 작업 (고객 IdP 관리자가 수행):**
1. Okta Admin Console > Applications > Create App Integration
2. Sign-in method: **SAML 2.0** 선택
3. General Settings:
   - App name: `Claude Enterprise`
4. SAML Settings:
   - Single sign-on URL: `위에서 메모한 ACS URL`
   - Audience URI (SP Entity ID): `위에서 메모한 Entity ID`
   - Name ID format: `EmailAddress`
   - Application username: `Email`
5. Attribute Statements:
   - `email` → `user.email`
   - `firstName` → `user.firstName`
   - `lastName` → `user.lastName`
6. Finish 클릭
7. "Sign On" 탭 > SAML Signing Certificates 에서 **Metadata URL** 복사

**Claude 측 작업 (계속):**
1. SSO 설정 화면에서 Okta Metadata URL 붙여넣기
2. "Test SSO" 클릭 → 새 탭에서 Okta 로그인 화면이 뜨고 성공하면 ✓
3. "Enable SSO" 클릭

**확인 방법:** 시크릿 모드 브라우저에서 claude.ai 접속 → 회사 이메일 입력 → Okta 로그인 화면으로 리다이렉트되면 성공

---

#### Azure AD (Entra ID) 기준 설정 절차

**Claude 측 작업:** Okta와 동일하게 ACS URL, Entity ID 메모

**Azure 측 작업:**
1. Azure Portal > Entra ID > Enterprise Applications > New Application
2. "Create your own application" > `Claude Enterprise` 이름 입력
3. Single sign-on > SAML 선택
4. Basic SAML Configuration:
   - Identifier (Entity ID): `위에서 메모한 Entity ID`
   - Reply URL (ACS): `위에서 메모한 ACS URL`
5. User Attributes & Claims:
   - `emailaddress` → `user.mail`
6. SAML Certificates 섹션에서 **App Federation Metadata Url** 복사

**Claude 측 작업 (계속):** Metadata URL 붙여넣기 → Test → Enable

**확인 방법:** 동일 (시크릿 모드에서 리다이렉트 확인)

---

### 2.3 도메인 캡처 활성화

1. Settings > Security > Domain Capture
2. 회사 도메인 입력 (예: `company.com`)
3. DNS TXT 레코드 인증 (고객 IT팀에 요청):
   - 레코드 타입: `TXT`
   - 호스트: `_claude-verification.company.com`
   - 값: Claude가 제공하는 인증 문자열
4. "Verify" 클릭 → DNS 전파 후 (최대 48시간, 보통 수 분) 확인

**확인 방법:** "Domain verified" 표시

---

### 2.4 SSO 강제 적용

> ⚠️ 반드시 SSO 테스트가 완벽히 통과한 후에만 진행하세요. 잘못 강제하면 전원 로그인 불가!

1. Settings > Security > Single Sign-On
2. "Require SSO for all members" 활성화

**확인 방법:** 비SSO 로그인 시도 시 "SSO required" 메시지 표시

---

### 2.5 SCIM 프로비저닝 설정

> 목적: IdP에서 사용자 추가/삭제 시 Claude에도 자동 반영

#### Okta 기준

**Claude 측:**
1. Settings > Security > Provisioning
2. "Enable SCIM" 클릭
3. 아래 값 메모:
   - **SCIM Base URL**
   - **SCIM Bearer Token**

**Okta 측:**
1. Claude Enterprise 앱 > Provisioning 탭 > "Configure API Integration"
2. 체크: Enable API integration
3. Base URL: `위 SCIM Base URL`
4. API Token: `위 SCIM Bearer Token`
5. "Test API Credentials" → 성공 확인
6. Provisioning > To App 에서 활성화:
   - ✓ Create Users
   - ✓ Update User Attributes
   - ✓ Deactivate Users
7. Assignments 탭에서 파일럿 그룹 할당

#### Azure AD 기준

1. Claude Enterprise 앱 > Provisioning > Automatic
2. Tenant URL: `SCIM Base URL`
3. Secret Token: `SCIM Bearer Token`
4. "Test Connection" → 성공 확인
5. Mappings에서 기본 매핑 유지
6. Provisioning Status: On

**확인 방법:**
- IdP에서 테스트 사용자를 Claude 그룹에 추가
- 수 분 내 해당 사용자가 Claude 멤버 목록에 나타나면 성공
- IdP에서 제거 → Claude에서도 비활성화되는지 확인

---

### 2.6 시트 할당

1. Settings > Organization > Members
2. 각 사용자에게 적절한 시트 배정:

| 대상 | 시트 유형 |
|------|----------|
| 일반 직원 | Chat 시트 |
| 개발자 | Chat+Code 시트 또는 Claude Enterprise 시트 |
| 임원/파워유저 | Claude Enterprise 시트 |

3. (사용량 기반 플랜) Spend Limits 설정:
   - Settings > Billing > Spend Limits
   - 팀/개인별 월간 상한 설정 (처음엔 넉넉하게, 추후 조정)

**확인 방법:** 개발자 계정으로 로그인 → 터미널에서 `claude` 명령어 실행 가능하면 Code 시트 정상

---

## 3. 커넥터 연동 작업 (Day 3~5)

### 3.1 Google Drive 연결

1. Claude 대화 화면 > 클립 아이콘 또는 Settings > Connectors
2. "Google Drive" 선택
3. Google OAuth 로그인 → 필요 권한 승인
4. 연결할 드라이브 범위 선택 (전체 / 특정 폴더)

**확인 방법:** 대화에서 "Google Drive에서 [파일명] 찾아줘" → 파일을 참조하면 성공

### 3.2 GitHub 연결

1. Settings > Connectors > GitHub
2. "Connect GitHub" 클릭
3. GitHub OAuth → 조직 접근 승인
4. 연결할 Repository 선택

**확인 방법:** "이 리포의 README 요약해줘" → 내용을 가져오면 성공

### 3.3 Slack 연결

1. Settings > Connectors > Slack
2. "Install Claude for Slack" 클릭
3. Slack 워크스페이스 선택 → 권한 승인
4. 사용할 채널 설정

**확인 방법:** Slack에서 `@Claude` 멘션 → 응답하면 성공

### 3.4 Microsoft 365 연결

1. Settings > Connectors > Microsoft 365
2. "Connect" 클릭 → Microsoft OAuth 로그인
3. 관리자 동의 (Admin Consent) 필요:
   - Azure Portal > Entra ID > Enterprise Apps > Claude > Permissions
   - "Grant admin consent for [Organization]" 클릭
4. 연결 범위: Outlook, OneDrive, Teams 등 선택

**확인 방법:** "오늘 이메일 중 [키워드] 관련 내용 정리해줘" → Outlook 데이터 참조 시 성공

---

## 4. 보안 설정 작업 (Day 5~7)

### 4.1 IP 허용목록 설정

1. Settings > Security > IP Allowlisting
2. "Enable IP Restrictions" 활성화
3. 허용 IP 범위 입력:
   ```
   203.0.113.0/24        ← 회사 사무실 IP 대역
   198.51.100.0/24       ← VPN IP 대역
   ```
4. "Save" 클릭

> ⚠️ 본인 IP가 포함되지 않으면 즉시 잠기므로, 반드시 현재 접속 중인 IP 포함 확인!

**확인 방법:** 회사 네트워크 외부(모바일 데이터 등)에서 접속 시도 → 차단되면 성공

### 4.2 데이터 보존 정책 설정

1. Settings > Security > Data Retention
2. 보존 기간 선택:
   - 고객 요건에 따라: 1일 / 7일 / 30일 / 90일 / 1년 / 무기한
3. "Save" 클릭

**확인 방법:** 설정 화면에서 선택한 기간이 표시되면 완료

### 4.3 감사 로그 및 Compliance API 설정

1. Settings > Security > Audit Logs
2. Audit Logs 활성화 확인 (Enterprise는 기본 활성)
3. Compliance API 접근:
   - Settings > Security > Compliance API
   - API Key 생성
   - 이 키를 고객 보안팀에 전달 (DLP/SIEM 연동용)

**확인 방법:** Compliance API 엔드포인트에 GET 요청 → 200 응답 + 로그 데이터 반환

### 4.4 테넌트 제한 설정 (선택)

> 목적: 직원이 다른 회사의 Claude 워크스페이스에 접근 못 하도록 네트워크 수준에서 차단

1. Settings > Security > Tenant Restrictions
2. 제한 헤더 정보 확인
3. 고객 프록시/방화벽 팀에 전달:
   - 프록시에서 `claude.ai`로 가는 요청에 테넌트 제한 헤더 삽입
   - 헤더: `X-Claude-Allowed-Tenants: [WORKSPACE_ID]`

**확인 방법:** 다른 조직의 Claude 워크스페이스 접근 시도 → 차단 메시지 표시

---

## 5. Claude Code 활성화 (개발팀 대상)

### 5.1 관리자 작업

1. Settings > Organization > Members
2. 개발자에게 Chat+Code 또는 Claude Enterprise 시트 할당
3. (사용량 기반) Settings > Billing > Spend Limits에서 개발팀 예산 설정

### 5.2 개발자 안내 (이 내용을 개발자에게 전달)

```bash
# 1. Claude Code 설치
# macOS / Linux / WSL:
curl -fsSL https://claude.ai/install.sh | bash

# Windows (PowerShell):
irm https://claude.ai/install.ps1 | iex

# 2. 터미널 재시작 후 실행
claude

# 3. 로그인 방식 선택
# → "Claude account with subscription" 선택
# → 브라우저에서 회사 SSO로 로그인

# 4. 확인
claude --version
```

### 5.3 문제 발생 시

| 증상 | 해결 |
|------|------|
| Enterprise 옵션이 안 보임 | `claude update` 실행 후 터미널 재시작 |
| 다른 계정으로 로그인됨 | `/logout` → `/login` 재실행 |
| API Key 방식에서 전환 | `/logout` → `/login` → "Claude account with subscription" |

---

## 6. 인수인계 (핸드오프) 체크리스트

고객에게 넘기기 전 아래를 모두 확인하고 문서화합니다.

### 6.1 완료 확인 체크리스트

| # | 항목 | 상태 |
|---|------|:---:|
| 1 | SSO 로그인 정상 동작 | ☐ |
| 2 | SCIM 동기화 정상 (추가/삭제 테스트 완료) | ☐ |
| 3 | 도메인 캡처 활성화 | ☐ |
| 4 | SSO 강제 적용 | ☐ |
| 5 | 시트 할당 완료 (Chat / Chat+Code) | ☐ |
| 6 | 커넥터 연결 완료 및 테스트 | ☐ |
| 7 | IP 허용목록 설정 (해당 시) | ☐ |
| 8 | 데이터 보존 정책 설정 | ☐ |
| 9 | Audit Logs / Compliance API 활성화 | ☐ |
| 10 | Claude Code 설치 및 테스트 (해당 시) | ☐ |
| 11 | Spend Limits 설정 | ☐ |
| 12 | 관리자 교육 완료 | ☐ |

### 6.2 고객에게 전달할 문서

| 문서 | 내용 |
|------|------|
| 구성 완료 보고서 | 뭘 설정했는지 요약 (SSO, SCIM, 커넥터, 보안 등) |
| 관리자 운영 가이드 | 시트 추가/삭제, 커넥터 관리, 비용 모니터링 방법 |
| 사용자 온보딩 가이드 | 직원 배포용 "Claude 시작하기" 문서 |
| 장애 대응 절차 | 문제 발생 시 누구에게 연락하는지 |

### 6.3 에스컬레이션 경로

| 단계 | 담당 | 연락처 |
|------|------|--------|
| 1차 | 고객 내부 IT팀 | (고객 제공) |
| 2차 | 파트너 엔지니어 (우리) | (우리 연락처) |
| 3차 | Anthropic Support | https://support.claude.com/ |

---

## 7. 트러블슈팅 런북

### 7.1 빠른 대응 표

| 증상 | 1차 확인 | 2차 조치 |
|------|----------|----------|
| SSO 로그인 실패 | IdP > Claude 앱 할당 여부 확인 | ACS URL, Entity ID, 인증서 만료 확인 |
| SCIM 동기화 안 됨 | IdP > Provisioning 로그 확인 | SCIM Token 재발급 후 재연결 |
| "Access denied" 표시 | IP 허용목록에 해당 IP 포함 여부 | VPN 연결 확인, IP 범위 추가 |
| 커넥터 끊김 | 해당 서비스(Google, GitHub 등) OAuth 상태 | 커넥터 재인증 |
| Claude Code "no subscription" | 시트 유형 확인 (Chat-only인지) | Admin에서 Chat+Code로 변경 |
| 사용량 초과 경고 | Spend Limits 설정 확인 | 한도 상향 또는 사용 패턴 리뷰 |

### 7.2 로그 확인 위치

| 항목 | 위치 |
|------|------|
| 사용자 활동 로그 | Settings > Security > Audit Logs |
| SCIM 동기화 로그 | IdP 관리콘솔 > Provisioning Logs |
| Compliance API | `GET https://api.claude.com/compliance/v1/logs` (API Key 필요) |
| Claude Code 로그 | 사용자 터미널에서 `claude logs` |

### 7.3 Anthropic 지원 요청 시 준비할 것

- 워크스페이스 ID (Settings에서 확인)
- 문제 발생 시각 (UTC)
- 영향받는 사용자 이메일
- 에러 메시지 스크린샷
- 재현 절차

지원 요청: https://support.claude.com/en/articles/9015913-how-to-get-support
