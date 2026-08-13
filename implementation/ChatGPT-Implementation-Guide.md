# ChatGPT Enterprise 파트너 엔지니어 실행 가이드

> 이 문서는 파트너 엔지니어가 고객사에 ChatGPT Enterprise를 구축할 때,
> 별도 문서를 찾아보지 않고 이 파일만 보고 작업을 완료할 수 있도록 작성되었습니다.

---

## 1. 사전 수집 체크리스트 (고객에게 받을 것)

### 1.1 필수 수집 항목

| # | 항목 | 예시 | 확인 |
|---|------|------|:---:|
| 1 | 회사 이메일 도메인 | `@company.com` | ☐ |
| 2 | IdP(인증 시스템) 종류 | Okta / Azure AD / Google Workspace / OneLogin | ☐ |
| 3 | IdP 관리자 연락처 | IT팀 담당자 이메일 | ☐ |
| 4 | 예상 사용자 수 | 500명 | ☐ |
| 5 | Standard Seat / Codex Seat 비율 | Standard 450, Codex-only 50 | ☐ |
| 6 | 보안 요건 | IP 제한, EKM, Data Residency, Lockdown Mode | ☐ |
| 7 | DLP/SIEM 도구 | Microsoft Purview / Netskope / CrowdStrike 등 | ☐ |
| 8 | Workspace Owner 될 사람 | owner@company.com | ☐ |
| 9 | 그룹/부서 구조 | 엔지니어링, 마케팅, 영업, HR 등 | ☐ |
| 10 | 결제 담당자 | finance@company.com | ☐ |
| 11 | 모바일 관리 (Intune) 여부 | 예/아니요 | ☐ |
| 12 | Data Residency 요건 지역 | US / EU / 없음 | ☐ |

### 1.2 IdP별 추가 수집

**Okta:**
- Okta 도메인 URL
- Admin Console 접근 가능한 담당자

**Azure AD (Entra ID):**
- Tenant ID
- 전역 관리자 또는 Enterprise App 등록 권한자

**Google Workspace:**
- Super Admin 연락처
- SAML App 생성 권한 확인

---

## 2. 기본 설정 (Day 1~3)

### 2.1 테넌트 및 워크스페이스 확인

OpenAI 영업팀과 계약 완료 후, Workspace Owner가 최초 접속:
1. https://chatgpt.com 로그인
2. 워크스페이스 이름, 표시 이름 설정
3. Global Admin Console 접근 확인: https://chatgpt.com/admin

**확인 방법:** Admin 페이지에서 "Workspace Settings" 메뉴가 보이면 성공

---

### 2.2 도메인 인증

1. Global Admin Console > Domains
2. "Add Domain" > `company.com` 입력
3. 인증 방법 선택:
   - **DNS TXT 레코드** (권장):
     - 레코드 타입: `TXT`
     - 호스트: `_openai-domain-verification.company.com`
     - 값: OpenAI가 제공하는 인증 문자열
   - 또는 HTML 파일 업로드
4. "Verify" 클릭

> 💡 DNS 전파에 최대 48시간 걸릴 수 있으나 보통 수 분 내 완료

**확인 방법:** Domains 목록에서 상태가 "Verified" 표시

---

### 2.3 SSO 설정

#### Okta 기준

**ChatGPT Global Admin Console 측:**
1. Global Admin Console > Identity > SSO
2. "Configure SSO" > SAML 선택
3. 아래 값을 메모:
   - **ACS URL**
   - **Entity ID (Audience)**

**Okta 측 (고객 IdP 관리자):**
1. Admin > Applications > Create App Integration > SAML 2.0
2. General:
   - App name: `ChatGPT Enterprise`
3. SAML Settings:
   - Single sign-on URL: `ACS URL`
   - Audience URI: `Entity ID`
   - Name ID format: `EmailAddress`
   - Application username: `Email`
4. Attribute Statements:
   - `email` → `user.email`
   - `firstName` → `user.firstName`
   - `lastName` → `user.lastName`
5. Finish → Sign On 탭 > Metadata URL 복사

**ChatGPT 측 (계속):**
1. Metadata URL 붙여넣기 (또는 Metadata XML 업로드)
2. "Test" > 새 탭에서 Okta 로그인 성공 확인
3. "Enable" 클릭
4. (선택) "Require SSO" 체크 → 전원 SSO 강제

#### Azure AD 기준

**ChatGPT 측:** 동일하게 ACS URL, Entity ID 메모

**Azure 측:**
1. Entra ID > Enterprise Applications > New > "Create your own"
2. Name: `ChatGPT Enterprise`
3. Single sign-on > SAML
4. Basic SAML Configuration:
   - Identifier: `Entity ID`
   - Reply URL: `ACS URL`
5. User Attributes: `emailaddress` → `user.mail`
6. SAML Certificates > App Federation Metadata Url 복사

**ChatGPT 측:** Metadata URL 입력 → Test → Enable

**확인 방법:** 시크릿 브라우저 > chatgpt.com > 회사 이메일 입력 > IdP 로그인 화면으로 리다이렉트

---

### 2.4 Directory Sync (SCIM) 설정

**ChatGPT 측:**
1. Global Admin Console > Identity > Directory Sync
2. "Enable Directory Sync"
3. 메모:
   - **SCIM Endpoint URL**
   - **Bearer Token**

**Okta 측:**
1. ChatGPT Enterprise 앱 > Provisioning > "Configure API Integration"
2. ✓ Enable API integration
3. Base URL: `SCIM Endpoint URL`
4. API Token: `Bearer Token`
5. "Test API Credentials" → Success
6. To App 설정:
   - ✓ Create Users
   - ✓ Update User Attributes
   - ✓ Deactivate Users
7. Assignments에서 대상 그룹 할당

**Azure AD 측:**
1. ChatGPT Enterprise 앱 > Provisioning > Automatic
2. Tenant URL: `SCIM Endpoint URL`
3. Secret Token: `Bearer Token`
4. Test Connection → Success
5. Start provisioning

**확인 방법:**
- IdP에서 테스트 유저를 그룹에 추가
- 수 분 내 ChatGPT Admin > Members에 해당 유저 출현
- IdP에서 제거 → ChatGPT에서 비활성화 확인

---

### 2.5 그룹 및 RBAC 설정

1. Admin > Members > Groups
2. 그룹 생성 (부서 또는 기능별):
   - `engineering` - 개발팀
   - `marketing` - 마케팅팀
   - `security-team` - 보안팀 (Lockdown Mode 대상)
3. SCIM 그룹과 매핑 (Directory Sync 시 자동)

4. Admin > Permissions & Roles
5. 커스텀 역할 생성 (필요 시):
   - `GPT Builder`: GPT 생성/편집 가능
   - `Codex User`: Codex 접근 가능
   - `Restricted User`: Lockdown Mode 적용

6. 그룹에 역할 할당

**확인 방법:** 각 그룹 멤버가 할당된 역할에 맞는 기능만 보이는지 확인

---

### 2.6 워크스페이스 설정

1. Admin > Workspace Settings
2. 설정 항목:

| 항목 | 작업 |
|------|------|
| Workspace name | 회사명 입력 |
| Public display name | 외부 표시 이름 |
| Workspace Instructions | "이 AI는 [회사명]의 업무용입니다. 기밀정보를 입력하지 마세요." 등 |
| Workspace Policy | 회사 AI 사용 정책 텍스트 입력 (직원에게 첫 접속 시 표시) |
| Default model | 시작 모델 및 추론 수준 설정 |
| Fast Mode | 활성화/비활성화 |
| Work Local / Work Cloud | 기본 역할에 대해 활성화 여부 결정 |

**확인 방법:** 일반 멤버 계정으로 로그인 → Workspace Policy 동의 화면 → 설정한 기본 모델로 대화 시작

---

## 3. 기능 활성화 (Day 3~5)

### 3.1 Apps & GPTs 설정

1. Admin > Permissions & Roles > Default workspace role
2. 설정 항목:

| 기능 | 권장 초기 설정 |
|------|--------------|
| GPT 생성 | 빌더 역할에만 허용 |
| GPT 공유 | 워크스페이스 내부만 |
| Apps 설치 | 관리자 승인 후 허용 |
| 허용 OAuth 도메인 | 필요한 도메인만 등록 (예: `github.com`, `atlassian.com`) |
| MCP Apps (Developer Mode) | 개발팀에만 허용 |

3. 허용 도메인 등록:
   - Admin > Permissions > Approved Domains
   - `github.com`, `slack.com`, 필요한 도메인 추가

### 3.2 Company Knowledge 연결

1. Admin > Company Knowledge (또는 해당 메뉴)
2. "Add Knowledge Source"
3. 파일 업로드 또는 연동:
   - PDF, DOCX, TXT 등 직접 업로드
   - 또는 Apps with Sync로 외부 소스 연결
4. 대상 범위 설정 (전체 워크스페이스 / 특정 그룹)

**확인 방법:** 대화에서 "회사 휴가 정책이 어떻게 돼?" → Company Knowledge 기반 답변이 오면 성공

### 3.3 Work & Codex 활성화

1. Admin > Permissions & Roles
2. Work 설정:
   - Work Local: 데스크톱 앱에서 로컬 파일 기반 작업
   - Work Cloud: 클라우드에서 리서치/분석 태스크
   - 기본 역할 또는 특정 그룹에만 활성화
3. Codex 설정:
   - Codex 접근 가능한 역할/그룹 지정
   - Codex Seat이 별도인 경우: Admin > Members에서 시트 유형 할당

**확인 방법:**
- Work: 대화에서 "Work" 모드 전환 가능한지 확인
- Codex: https://chatgpt.com/codex 접근 가능한지 확인

### 3.4 Workspace Agents (선택)

1. Admin > Workspace Agents
2. "Create Agent" > 이름, 지침, 지식 소스 설정
3. (선택) Slack 배포:
   - Admin > Workspace Agents > "Deploy to Slack"
   - Slack 워크스페이스 연결 → 채널에 에이전트 초대

**확인 방법:** Slack에서 에이전트 멘션 → 설정한 지식 기반 답변

---

## 4. 보안 설정 (Day 5~7)

### 4.1 IP 허용목록

1. Admin > Security > IP Allowlisting
2. "Enable" 클릭
3. 허용 IP/CIDR 입력:
   ```
   203.0.113.0/24        ← 사무실
   198.51.100.0/24       ← VPN
   ```
4. "Save"

> ⚠️ 현재 접속 IP가 포함되지 않으면 즉시 잠김! 반드시 자신의 IP 포함 확인!

**확인 방법:** 허용 목록 외 IP에서 접속 시도 → 차단

### 4.2 Compliance Logs Platform 설정

1. Admin > Security > Compliance
2. "Enable Compliance Logs" 클릭
3. API Key 생성 → 보관
4. 파트너 도구 연동 (아래 예시)

#### Microsoft Purview 연동

1. Microsoft Purview 관리 센터 접속
2. Data connectors > "ChatGPT Enterprise" 추가
3. ChatGPT Compliance API Key 입력
4. 동기화 시작

#### Netskope 연동

1. Netskope Admin Console > API-enabled Protection
2. "Add ChatGPT Enterprise" > Next Generation API 선택
3. Workspace ID, Compliance API Key 입력
4. "Connect" → 상태: Connected

**확인 방법:**
- Compliance Logs API 직접 호출:
  ```
  GET https://chatgpt.com/public/admin/api/compliance/logs
  Headers: Authorization: Bearer YOUR_API_KEY
  ```
- 200 응답 + 로그 데이터 반환

### 4.3 Lockdown Mode (고보안 팀 전용)

1. Admin > Permissions & Roles
2. `security-team` 등 해당 그룹의 역할에서:
   - Lockdown Mode: Enable
3. 제한되는 기능:
   - 웹 검색/브라우징
   - 외부 네트워크 기능

**확인 방법:** Lockdown 대상 사용자로 로그인 → 웹 검색 시도 시 "이 기능은 사용할 수 없습니다" 표시

### 4.4 EKM (Enterprise Key Management) 설정

> OpenAI 영업팀/계정 매니저와 별도 협의 필요한 기능

1. OpenAI 계정 매니저에게 EKM 활성화 요청
2. 고객의 키 관리 시스템 정보 제공 (AWS KMS ARN, Azure Key Vault URI 등)
3. OpenAI 측에서 연결 구성 후 확인

### 4.5 Data Residency 설정

1. Admin > Security > Data Residency (또는 계약 시 설정)
2. 데이터 상주 지역 선택: US / EU
3. Inference Residency (추론 지역) 선택 (가용 시)

> 이 설정은 워크스페이스 생성 시 또는 계약 시 결정되며, 변경이 어려울 수 있음

### 4.6 Intune 모바일 관리 (선택)

> 전제: 테넌트에 SSO가 연결되어 있어야 함

1. Microsoft Endpoint Manager (Intune) 에서 ChatGPT 앱 등록
2. App Protection Policy 설정
3. 대상 그룹에 정책 배포

참고: [Setting up ChatGPT for Intune](https://help.openai.com/en/articles/20001232)

---

## 5. 사용량 제어 설정 (Day 7~8)

### 5.1 사용량 알림 및 한도

1. Admin > Usage & Billing > Usage Controls
2. 설정:

| 항목 | 권장 초기값 |
|------|-----------|
| 주간 사용량 알림 | 활성화 (패턴 파악용) |
| 하드 한도 | 처음엔 미설정 (알림으로 먼저 모니터링) |
| 역할별 한도 | Codex 대량 사용 역할에만 설정 |
| 멤버 비용 가시성 | 활성화 (직원 본인 사용량 확인 가능) |

### 5.2 Impact Survey 설정

1. Admin > Analytics > Impact Surveys
2. "Enable" 클릭
3. 설문 주기 설정 (월간 권장)
4. 질문 커스터마이즈 (기본 질문 사용 가능)

**확인 방법:** Analytics 대시보드에서 설문 응답 데이터 확인

---

## 6. 인수인계 (핸드오프)

### 6.1 완료 확인 체크리스트

| # | 항목 | 상태 |
|---|------|:---:|
| 1 | 도메인 인증 완료 | ☐ |
| 2 | SSO 설정 및 테스트 완료 | ☐ |
| 3 | SSO 강제 적용 (해당 시) | ☐ |
| 4 | Directory Sync (SCIM) 동작 확인 | ☐ |
| 5 | 그룹 생성 및 RBAC 할당 | ☐ |
| 6 | 워크스페이스 설정 (이름, 정책, 기본 모델) | ☐ |
| 7 | Apps/GPTs 권한 설정 | ☐ |
| 8 | Company Knowledge 연결 | ☐ |
| 9 | Work / Codex 활성화 | ☐ |
| 10 | IP 허용목록 설정 (해당 시) | ☐ |
| 11 | Compliance Logs + DLP/SIEM 연동 | ☐ |
| 12 | Lockdown Mode 설정 (해당 시) | ☐ |
| 13 | EKM 설정 (해당 시) | ☐ |
| 14 | Data Residency 설정 (해당 시) | ☐ |
| 15 | 사용량 알림/한도 설정 | ☐ |
| 16 | 관리자 교육 완료 | ☐ |

### 6.2 고객에게 전달할 문서

| 문서 | 내용 |
|------|------|
| 구성 보고서 | 설정된 항목 전체 요약 (SSO, SCIM, 보안, 권한 등) |
| 관리자 운영 가이드 | 멤버 관리, 시트 변경, 앱 승인, 비용 모니터링 |
| 사용자 온보딩 가이드 | 직원 배포용 "ChatGPT Enterprise 시작하기" |
| Compliance 운영 가이드 | 감사 로그 확인법, DLP 파트너 연동 관리 |
| 장애 대응 절차 | 에스컬레이션 경로, 지원 요청 방법 |

### 6.3 에스컬레이션 경로

| 단계 | 담당 | 연락처 |
|------|------|--------|
| 1차 | 고객 Workspace Admin | (고객 제공) |
| 2차 | 파트너 엔지니어 (우리) | (우리 연락처) |
| 3차 | OpenAI Support | https://help.openai.com/en/articles/6614161 |
| DLP 파트너 이슈 | 파트너사 먼저 → OpenAI | 파트너가 케이스 생성 |

---

## 7. 트러블슈팅 런북

### 7.1 빠른 대응 표

| 증상 | 1차 확인 | 2차 조치 |
|------|----------|----------|
| SSO 로그인 실패 | Global Admin > SSO 설정 확인 | IdP에서 ACS URL, 인증서 만료 확인 |
| SCIM 동기화 안 됨 | IdP Provisioning 로그 | Token 재발급 → 재연결 |
| "Access denied" | IP 허용목록 | 해당 IP 추가 또는 VPN 확인 |
| Codex 접근 불가 | 시트 유형 확인 (Codex-only vs Standard) | 시트 업그레이드 또는 URL 확인 |
| Work Cloud 안 됨 | Permissions > 해당 역할의 Work Cloud 설정 | 활성화 |
| App 연결 실패 | Approved Domains 확인 | OAuth 도메인 추가 |
| "Rate limited" 메시지 | 남용 가드레일 | 정상 사용이면 Support 문의 |
| Compliance API 에러 | API Key 유효성 | 키 재발급 |

### 7.2 로그 확인 위치

| 항목 | 위치 |
|------|------|
| 사용자 활동 | Admin > Analytics (대시보드) |
| 감사 이벤트 | Compliance Logs Platform (API) |
| SCIM 동기화 | IdP Admin Console > Provisioning Logs |
| SSO 인증 | IdP Admin Console > System Log |
| DLP 이벤트 | 파트너 도구 대시보드 (Purview, Netskope 등) |

### 7.3 OpenAI Support 요청 시 준비할 것

- Workspace ID (Admin > Settings에서 확인)
- 문제 발생 시각 (UTC 기준)
- 영향받는 사용자 이메일
- 에러 메시지 또는 스크린샷
- 재현 절차
- (Compliance 이슈 시) Workspace Owner의 정보 공유 동의

지원 요청: https://help.openai.com/en/articles/6614161
서비스 상태: https://status.openai.com/
