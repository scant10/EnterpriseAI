# ChatGPT Enterprise 파트너 아키텍트 플레이북

> 작성 기준: OpenAI 공식 Help Center (2026년 8월 기준)
> 대상: ChatGPT Enterprise 도입 고객을 상대로 아키텍팅 및 구축 업무를 수행하는 파트너 아키텍트
> 💡 이 문서는 AI나 IT에 익숙하지 않은 분도 이해할 수 있도록 주요 용어를 풀어서 설명합니다.

---

## 1. 제품 개요

### 1.1 ChatGPT Enterprise란?

ChatGPT Enterprise는 **OpenAI가 만든 "회사 전용 ChatGPT"**입니다.

개인용 ChatGPT와 뭐가 다르냐면:
- 직원이 입력한 내용이 AI 학습에 **사용되지 않습니다**
- 관리자가 "누가 무엇을 쓸 수 있는지" **중앙에서 통제**할 수 있습니다
- 보안 규정을 지키기 위한 **감사, 암호화, 접근 제한** 기능이 있습니다
- 기본 모델에 대해 **사실상 무제한** 메시지를 보낼 수 있습니다

> 비유: 개인 ChatGPT가 "동네 카페에서 혼자 쓰는 AI"라면, Enterprise는 "회사 건물 안에 설치된, 보안 카드 찍고 들어가는 AI 회의실"입니다.

### 1.2 무엇이 포함되나요?

| 기능 | 쉬운 설명 |
|------|----------|
| **Work** | AI가 리서치, 분석, 보고서 작성을 해주는 에이전트. PC에서(Local) 또는 클라우드에서(Cloud) 작업 |
| **Codex** | 개발자용 코딩 에이전트. 코드를 읽고, 쓰고, 리뷰하고, 개선 |
| **GPTs** | "나만의 맞춤 AI"를 만드는 기능. 특정 업무에 특화된 AI를 코딩 없이 제작 |
| **Apps** | 외부 서비스(GitHub, Slack 등)를 ChatGPT에 연결하는 앱 |
| **Company Knowledge** | 회사 문서/데이터를 ChatGPT에 연결하여 "우리 회사에 대한 질문"에 답하게 만드는 기능 |
| **Deep Research** | AI가 웹을 심층 검색하여 긴 보고서를 자동 작성 |
| **Projects** | 대화를 주제별/고객별/프로젝트별로 정리하는 폴더 기능 |
| **Workspace Agents** | 회사 전용 AI 에이전트를 만들어 Slack 등에 배포 |

### 1.3 시트(좌석) 종류

| 시트 | 뭘 쓸 수 있나요? | 요금 방식 |
|------|-----------------|----------|
| **Standard ChatGPT Seat** | ChatGPT 전체 + GPTs + Apps + Work + Codex | 월 고정비 + 초과 사용 시 크레딧 과금 |
| **Codex Seat** | Codex(코딩 에이전트)만 사용 가능 (ChatGPT 접근 불가) | 고정비 없음, 사용한 만큼만 크레딧 과금 |

> 💡 "크레딧"이란? 사용량을 측정하는 포인트입니다. AI가 처리한 텍스트(토큰) 양에 따라 크레딧이 소비됩니다.

### 1.4 AI 모델 선택

사용자는 답변의 "깊이"를 선택할 수 있습니다:

| 레벨 | 언제 쓰나요? |
|------|------------|
| **Instant** | 간단한 질문, 빠른 답이 필요할 때 |
| **Medium** | 분석이 좀 필요한 일반 업무 |
| **High** | 복잡한 다단계 문제 해결 |
| **Extra High** | 아주 어려운 문제에 최대 사고력 투입 |

> 기본 모델은 **사실상 무제한** 사용 가능 (단, 남용 방지 가드레일 있음)

**참고 문서**: [Models & Limits](https://help.openai.com/en/articles/11165333-chatgpt-enterprise-and-edu-models-limits)

---

## 2. 아키텍처 (시스템 구조)

### 2.1 전체 흐름 (큰 그림)

```
[회사 (Tenant = 최상위 관리 단위)]
    └── [워크스페이스 (= 실제 업무 공간)]
            ├── 직원들 (Standard Seat / Codex Seat)
            ├── 그룹 (팀별 묶음)
            ├── 역할 (누가 뭘 할 수 있는지)
            ├── GPTs (맞춤 AI 도구)
            ├── Apps (외부 서비스 연결)
            ├── Company Knowledge (회사 지식)
            ├── Work (리서치/분석 에이전트)
            └── Codex (코딩 에이전트)

[로그인 흐름]
    직원 → 회사 SSO(예: Okta) → ChatGPT Enterprise 워크스페이스
```

> 💡 **"Tenant(테넌트)"란?** 회사 전체를 대표하는 최상위 관리 단위입니다. 하나의 Tenant 아래에 여러 워크스페이스가 있을 수 있습니다.

### 2.2 로그인과 사용자 관리

| 용어 | 쉬운 설명 |
|------|----------|
| **Global Admin Console** | 테넌트(회사) 수준의 인증 설정을 관리하는 관리자 화면 |
| **도메인 인증** | "이 도메인(@회사.com)은 진짜 우리 회사 거예요"라고 등록하는 것 |
| **SSO** | 회사 계정으로 한 번 로그인하면 ChatGPT도 바로 접속되는 방식 |
| **Directory Sync (SCIM)** | 회사 인사 시스템과 자동 연동. 입사→자동 계정 생성, 퇴사→자동 삭제 |
| **JIT** | 처음 로그인할 때 자동으로 계정이 만들어지는 방식 |

**핵심 권장**: 많은 직원을 초대하기 **전에** SSO와 SCIM을 먼저 설정하세요!

**참고 문서**: [SSO](https://help.openai.com/en/articles/10468051), [SCIM](https://help.openai.com/en/articles/10011769), [Global Admin Console](https://help.openai.com/en/articles/12289294)

### 2.3 역할과 권한

| 역할 | 뭘 할 수 있나요? |
|------|----------------|
| **Workspace Owner** | 모든 걸 할 수 있는 최고 관리자 (결제, 설정, 소유권) |
| **Workspace Admin** | 사용자 관리, 그룹 설정, 분석 열람, 앱 접근 제어 |
| **Analytics Viewer** | 사용량 통계만 볼 수 있는 읽기 전용 |
| **Custom Roles** | "우리 회사만의 역할"을 직접 만들기 (예: GPT빌더, 보안검토자) |

> 💡 **"그룹"이란?** 부서나 팀 단위로 사람을 묶어놓고, 그룹에 역할을 한 번에 부여하는 방식. 일일이 개인별로 설정할 필요 없음.

### 2.4 보안 기능

| 기능 | 쉬운 설명 |
|------|----------|
| **IP 허용목록** | "이 IP에서만 접속 가능"으로 제한 (회사 네트워크만) |
| **Lockdown Mode** | 웹 검색, 브라우징 등 외부 접근 기능을 완전 차단 (고보안 팀용) |
| **EKM (Enterprise Key Management)** | 데이터 암호화 열쇠를 우리 회사가 직접 관리 |
| **Data Residency** | 데이터가 특정 지역(국가)에만 저장되도록 설정 |
| **Inference Residency** | AI 추론(답변 생성)도 특정 지역에서만 실행 |
| **Intune 모바일 관리** | Microsoft Intune으로 모바일 접근 통제 |
| **데이터 학습 미사용** | 직원 입력 데이터를 모델 학습에 절대 사용하지 않음 |

**참고 문서**: [IP 허용목록](https://help.openai.com/en/articles/12111596), [Lockdown Mode](https://help.openai.com/en/articles/20001061), [EKM](https://help.openai.com/en/articles/20000943), [Data Residency](https://help.openai.com/en/articles/9903489)

---

## 3. 배포 가이드 (어떻게 도입하나요?)

OpenAI가 권장하는 9단계 체크리스트 기반입니다.

### Phase 1: 기본 설정 (뼈대 잡기)

| 순서 | 할 일 | 쉬운 설명 |
|------|-------|----------|
| 1 | 역할·시트 결정 | "누가 Owner? 누가 Admin? 누구한테 어떤 시트 줄까?" |
| 2 | 도메인 인증 | "이 도메인은 우리 회사 겁니다" 등록 |
| 3 | SSO + SCIM 구성 | 회사 로그인 시스템 연결 + 자동 사용자 동기화 |
| 4 | 그룹 + 역할 만들기 | 부서별 그룹 만들고, 각 그룹에 권한 부여 |
| 5 | 워크스페이스 설정 | 이름, 모양, AI 사용 정책, 안내 메시지 설정 |
| 6 | 모델 기본값 설정 | 처음 대화 시작할 때 어떤 모델/추론 수준으로 할지 |

### Phase 2: 기능 켜기

| 순서 | 할 일 | 쉬운 설명 |
|------|-------|----------|
| 7 | Apps/GPTs 활성화 | 어떤 외부 앱을 쓸 수 있게 할지, 누구에게 GPT 제작을 허용할지 |
| 8 | Company Knowledge 연결 | 회사 문서/데이터를 AI에 연결 |
| 9 | Work & Codex 활성화 | 리서치 에이전트와 코딩 에이전트를 어떤 팀에 열어줄지 |
| 10 | Workspace Agents 구성 | 회사 전용 에이전트 만들기 (필요 시 Slack에 배포) |

### Phase 3: 보안 설정

| 순서 | 할 일 | 쉬운 설명 |
|------|-------|----------|
| 11 | Compliance Logs 구성 | 감사 로그를 회사 보안 도구(SIEM, DLP)와 연결 |
| 12 | IP 허용목록 | 회사 네트워크에서만 접속 가능하도록 |
| 13 | Lockdown Mode (필요 시) | 고보안 팀은 외부 접근 완전 차단 |
| 14 | EKM (필요 시) | 암호화 키를 우리가 관리 |
| 15 | Data Residency (필요 시) | 데이터 저장 지역 지정 |

### Phase 4: 모니터링 & 확산

| 순서 | 할 일 | 쉬운 설명 |
|------|-------|----------|
| 16 | 분석 대시보드 확인 | 누가 얼마나 쓰고 있는지 모니터링 |
| 17 | Impact Survey 설정 | "AI 덕분에 시간 절약됐나요?" 직원 설문 |
| 18 | 사용량 제어 | 과도한 사용 방지 위한 알림/한도 설정 |
| 19 | 정기 리뷰 | 분기마다 역할, 앱, 보안 설정 재점검 |

**참고 문서**: [Admin Quickstart](https://help.openai.com/en/articles/20001264-chatgpt-enterprise-admin-quickstart)

---

## 4. 거버넌스 & 컴플라이언스

### 4.1 데이터 보호

| 질문 | 답변 |
|------|------|
| 우리 데이터로 AI를 학습하나요? | **아니요.** Enterprise 데이터는 모델 학습에 사용되지 않습니다 |
| 대화 기록은 어떻게 관리하나요? | Compliance Logs Platform으로 30일간 보관. 더 오래 보관하려면 자체 시스템으로 다운로드 |
| 데이터 삭제하면 어떻게 되나요? | 검색/인덱스에서 즉시 제거, 내부적으로 30일 이내 완전 삭제 |

### 4.2 감사/보안 도구 연동 (Compliance Platform)

ChatGPT Enterprise는 **20개 이상의 보안 도구**와 연동됩니다:

| 분류 | 대표 도구 |
|------|----------|
| DLP (정보유출 방지) | Microsoft Purview, Netskope, Forcepoint, Cyberhaven |
| SIEM (보안 이벤트 관리) | CrowdStrike, Palo Alto Networks, Zscaler |
| eDiscovery (법적 증거 수집) | Relativity, Global Relay, Smarsh |
| AI 보안 | Tenable, TrojAI, Zenity, Enkrypt AI |

> 💡 이 파트너 생태계는 ChatGPT Enterprise의 큰 강점입니다. 이미 쓰고 있는 보안 도구와 바로 연결 가능!

**참고 문서**: [Compliance Platform](https://help.openai.com/en/articles/9261474-openai-compliance-platform-for-enterprise-and-edu-customers)

### 4.3 사용 규칙 (이건 안 됩니다)

- 자동화 스크립트로 대량 데이터 추출 ❌
- 계정을 다른 사람과 공유 ❌
- ChatGPT 접근을 재판매하거나 제3자 서비스 구동 ❌

위반 시 일시 제한될 수 있으며, 오해라면 지원팀에 연락하여 해제 가능.

### 4.4 보안 인증

- SOC 2 Type II
- Data Residency (데이터 상주) 지원
- Inference Residency (추론 상주) 지원
- Enterprise Key Management (고객 관리 암호화)

---

## 5. 통합 (다른 도구와 연결하기)

### 5.1 외부 서비스 연결 방법

| 방식 | 쉬운 설명 |
|------|----------|
| **Apps** | OAuth(인증 방식)로 외부 서비스를 ChatGPT에 연결. 관리자가 허용 도메인 관리 |
| **Apps with Sync** | 외부 데이터를 ChatGPT 안으로 실시간 동기화 |
| **MCP Apps** | 개발자 모드에서 쓰는 고급 연결 방식 |
| **GPT Actions** | GPT 안에서 외부 API를 호출하는 기능 (예: "이 GPT는 Jira에 티켓도 만들 수 있어요") |
| **Company Knowledge** | 회사 문서를 업로드하면 ChatGPT가 그 내용으로 답변 |

### 5.2 주요 연동 대상

- **GitHub Enterprise**: 코드 저장소 연결 (전용 앱 템플릿 제공)
- **Slack**: Workspace Agents를 슬랙에 배포
- **Microsoft 365**: Outlook, Teams 등 연동

### 5.3 에이전트/자동화 기능

| 기능 | 쉬운 설명 |
|------|----------|
| **Work (Cloud)** | AI가 클라우드에서 리서치·분석·보고서 작성을 자동으로 수행 |
| **Work (Local)** | 내 PC의 파일을 기반으로 작업 (데스크톱 앱 필요) |
| **Codex** | 코드를 읽고, 쓰고, 리뷰하는 코딩 전용 에이전트 |
| **Workspace Agents** | 우리 회사 맞춤 AI 에이전트를 만들어 전사에 배포 |
| **GPTs** | 특정 업무에 특화된 "미니 AI"를 코딩 없이 제작·공유 |

---

## 6. 비용 관리

### 6.1 과금 방식

| 항목 | 설명 |
|------|------|
| Standard Seat | 월 고정비 + 유연 과금(크레딧) |
| Codex Seat | 고정비 없음! 쓴 만큼만 크레딧 과금 |
| 유연 과금 | 기본 포함량 초과 시, 토큰(AI가 처리한 텍스트 양) 기반 추가 비용 |

### 6.2 비용 통제 방법

| 방법 | 쉬운 설명 |
|------|----------|
| **주간 사용량 알림** | "이번 주 이만큼 썼어요" 알림 (먼저 패턴 파악용) |
| **하드 한도** | "이 이상은 쓸 수 없어요" 강제 차단 |
| **역할별 예산** | 특정 역할(그룹)에만 예산 설정 가능 |
| **멤버 비용 가시성** | 직원 본인이 자기 사용량을 볼 수 있게 할지 말지 |

> 💡 팁: 처음엔 "알림만" 설정해서 패턴을 파악한 후, 필요하면 하드 한도를 추가하세요.

### 6.3 모니터링

- **Workspace Analytics**: 채택률, 참여도, 기능별 사용량 대시보드
- **Impact Survey**: "AI 덕분에 일이 나아졌나요?" 정기 설문
- **Usage Exports**: 상세 데이터 내보내기

**참고 문서**: [Flexible Pricing](https://help.openai.com/en/articles/11487671-flexible-pricing-for-the-enterprise-edu-and-business-plans)

---

## 7. 어떤 부서에서 어떻게 쓸 수 있나요?

### 7.1 부서별 활용

| 부서 | 이렇게 쓸 수 있어요 |
|------|-------------------|
| **개발팀** | Codex로 코드 작성/리뷰/리팩토링, Deep Research로 기술 조사 |
| **마케팅** | 콘텐츠 초안, 캠페인 분석, 데이터 시각화 |
| **영업** | 제안서 작성, 고객 리서치, CRM 데이터 분석 |
| **법무** | 계약서 분석, 규정 조사, 법률 문서 초안 |
| **HR** | 채용 공고, 정책 문서, 교육 자료 작성 |
| **고객 지원** | 응답 템플릿 생성, FAQ 정리, 이슈 분류 |

### 7.2 Work & Codex 활용 시나리오

| 뭘 하고 싶은데? | 어떤 도구? | 어떻게? |
|----------------|----------|--------|
| 레거시 코드 현대화 | Codex | 옛날 코드를 분석해서 새 프레임워크로 마이그레이션 계획 자동 생성 |
| 시장 조사 보고서 | Work (Cloud) | 웹에서 정보 수집 → 정리 → 보고서 자동 완성 |
| 스프레드시트 분석 | Work (Local) | 내 PC의 엑셀 파일을 AI가 분석하고 차트 생성 |
| 코드 보안 점검 | Codex | 코드베이스 스캔 → 취약점 목록 + 수정 방안 제시 |

---

## 8. PoC 템플릿 (시범 운영 계획표)

### 8.1 기본 정보

| 항목 | 내용 |
|------|------|
| 목적 | "ChatGPT Enterprise가 우리 회사에 도움이 되는지" 검증 |
| 기간 | 2주 또는 4주 |
| 전제 조건 | OpenAI와 Enterprise 계약 체결, 회사 도메인 소유 |

### 8.2 빠른 PoC (2주)

| 주차 | 뭘 하나요? |
|------|-----------|
| **1주차** | 도메인 인증, SSO/SCIM 구성, 그룹/역할 설정, 파일럿 팀(20~50명) 초대 |
| **2주차** | 실무 활용 (GPTs, Apps, Work, Codex), 피드백 수집, "도입할까?" 판단 |

### 8.3 충분한 PoC (4주)

| 주차 | 뭘 하나요? |
|------|-----------|
| **1주차** | 기술 설정 (SSO, SCIM, 도메인, 그룹, 보안) |
| **2주차** | 온보딩, 교육, Apps/GPTs 구성, Company Knowledge 연결 |
| **3주차** | 심화 활용 (Codex 팀 투입, Work Cloud 활성화, Workspace Agents) |
| **4주차** | 효과 측정, 설문조사, Compliance 검증, 확대 계획 수립 |

### 8.4 성공/실패 판단 기준

| 측정 항목 | 목표 |
|-----------|------|
| 매주 실제 사용자 비율 | 참여자의 80% 이상 |
| 사용자 만족도 | 5점 만점에 4점 이상 |
| 시간 절감 | 주당 3시간 이상 (자가 보고) |
| Codex 작업 성공률 | 80% 이상 |
| 보안 이슈 | 0건 |

### 8.5 PoC 결과물

- 기술 설정 보고서
- 사용자 피드백 + Impact Survey 결과
- Analytics 대시보드 스냅샷
- 비용 분석 (시트 비용 + 크레딧 사용량)
- "도입한다/안 한다" 판단 + 전사 확대 로드맵

---

## 9. FAQ & 트러블슈팅

### 9.1 도입 전 자주 묻는 질문

**Q: ChatGPT Enterprise와 API는 같은 건가요?**
> A: 아니요. 완전 별개입니다. Enterprise 워크스페이스 멤버여도 API Platform에 자동 접근되지 않습니다. 각각 따로 가입/관리합니다.

**Q: 개인 유료 구독(Plus 등)에서 Enterprise로 옮기면?**
> A: 개인 구독은 자동 취소되고, 안 쓴 기간만큼 환불됩니다.

**Q: 워크스페이스를 여러 개 쓸 수 있나요?**
> A: 네. 여러 워크스페이스 사이를 전환할 수 있습니다. 단, 데이터는 워크스페이스 간에 이동되지 않습니다.

**Q: 개인 워크스페이스 병합(merge)을 되돌릴 수 있나요?**
> A: 아니요. 병합은 영구적입니다. 개인 대화/파일이 Enterprise 워크스페이스 관리 하에 놓이게 됩니다.

**Q: Codex Seat인데 ChatGPT가 안 돼요?**
> A: 정상입니다. Codex Seat은 Codex만 접근 가능하고, ChatGPT는 Standard Seat이 필요합니다.

### 9.2 설정할 때 흔히 겪는 문제

| 증상 | 원인 | 해결 방법 |
|------|------|----------|
| SSO 로그인 실패 | IdP와 설정 불일치 | Global Admin Console에서 ACS URL, Issuer, 인증서 확인 |
| SCIM 동기화 이상 | 그룹 매핑 누락 | IdP에서 ChatGPT SCIM 앱에 올바른 그룹 할당 |
| Codex가 안 열려요 | Codex Seat에서 ChatGPT 접근 시도 | Standard Seat으로 변경하거나, Codex 전용 경로로 접근 |
| App 연결 실패 | OAuth 도메인 미승인 | Admin > Permissions에서 허용 도메인 추가 |
| Work Cloud가 안 돼요 | 역할에 Work Cloud 권한 없음 | Permissions & Roles에서 해당 역할에 Work Cloud 접근 추가 |

### 9.3 운영 중 문제 해결

**"사용이 일시 제한됐어요":**
- 남용 방지 가드레일에 걸린 것. 자동 추출, 계정 공유, 재판매가 아닌지 확인
- 정상 사용이라면 지원팀에 연락하면 해제됨

**Compliance API 파트너 연동 문제:**
1. 먼저 파트너(예: Netskope, Purview)에 문의
2. 파트너가 "OpenAI 쪽 문제"라 판단하면 → 파트너가 OpenAI 지원팀에 케이스 생성
3. Workspace Owner가 OpenAI에 정보 공유 동의 필요

**모델이 안 보여요:**
- 모델 가용성은 워크스페이스 설정 + RBAC + 롤아웃 상태에 따라 다름
- Admin > Permissions에서 "Early Model Access" 토글 확인

---

## 10. 참고 자료 모음

### 공식 문서
| 자료 | 링크 |
|------|------|
| ChatGPT Enterprise 소개 | https://help.openai.com/en/articles/8265053-what-is-chatgpt-enterprise |
| 관리자 퀵스타트 (9단계) | https://help.openai.com/en/articles/20001264-chatgpt-enterprise-admin-quickstart |
| 전체 가이드 모음 | https://help.openai.com/en/collections/5688074-chatgpt-enterprise |
| Compliance Platform | https://help.openai.com/en/articles/9261474-openai-compliance-platform-for-enterprise-and-edu-customers |
| 모델 & 사용량 제한 | https://help.openai.com/en/articles/11165333-chatgpt-enterprise-and-edu-models-limits |
| 릴리스 노트 | https://help.openai.com/en/articles/10128477-chatgpt-enterprise-edu-release-notes |

### 관리 가이드
| 자료 | 링크 |
|------|------|
| 워크스페이스 설정 | https://help.openai.com/en/articles/8411955 |
| 멤버·시트·역할 관리 | https://help.openai.com/en/articles/8266401 |
| Groups (그룹) | https://help.openai.com/en/articles/9083985 |
| RBAC (역할 기반 접근 제어) | https://help.openai.com/en/articles/11750701 |

### 도움이 필요할 때
- Help Center: https://help.openai.com/
- 지원 요청: https://help.openai.com/en/articles/6614161
- 서비스 상태 확인: https://status.openai.com/
