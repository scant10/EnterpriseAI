# Enterprise AI 3개 제품 비교

> 작성 기준: 각 사 공식 문서 (2026년 8월 기준)
> 대상: "우리 회사에 어떤 제품이 맞을까?" 판단이 필요한 파트너 아키텍트 및 고객
> 💡 전문 용어를 최대한 풀어서 설명합니다.

---

## 1. 세 줄 요약 — 각 제품은 뭔가요?

| 제품 | 한 줄 설명 | 만든 회사 |
|------|-----------|----------|
| **Claude Enterprise** | 회사 전체가 쓰는 AI 대화 + 코딩 에이전트 + 자동화 플랫폼 | Anthropic |
| **Gemini Enterprise** | Google Cloud 위에서 동작하는 사내 AI 검색 + 에이전트 개발 플랫폼 | Google |
| **ChatGPT Enterprise** | 가장 유명한 AI 챗봇의 회사 전용 버전 + 코딩 에이전트 + 보안 도구 연동 | OpenAI |

> 쉬운 비유:
> - Claude = "AI 비서 + AI 개발자를 한 팀으로 고용"
> - Gemini = "회사 내부에 AI로 만든 구글 검색 + AI 직원을 배치"
> - ChatGPT = "가장 대중적인 AI를 회사 보안 안에서 안전하게 사용"

---

## 2. 핵심 기능 비교

### 2.1 로그인 & 보안

| 기능 | Claude | Gemini | ChatGPT | 이게 뭔데? |
|------|:---:|:---:|:---:|------|
| SSO (회사 계정 로그인) | ✓ | ✓ | ✓ | 회사 Okta/Azure AD 등으로 한 번에 로그인 |
| SCIM (자동 사용자 관리) | ✓ | △ (WIF 방식) | ✓ | 입사→자동 생성, 퇴사→자동 삭제 |
| IP 제한 | ✓ | ✓ (VPC-SC) | ✓ | 회사 네트워크에서만 접속 |
| 고객 관리 암호화 키 | ✗ | ✓ (CMEK) | ✓ (EKM) | 암호화 열쇠를 우리가 관리 |
| 데이터 저장 지역 설정 | ✗ | ✓ | ✓ | "한국에만 저장해줘" 가능 |
| AI 학습에 데이터 미사용 | ✓ | ✓ | ✓ | 3개 모두 기본! |
| VPC 네트워크 보호 | ✗ | ✓ | ✗ | Google Cloud 전용 네트워크 울타리 |
| Lockdown Mode | ✗ | ✗ | ✓ | 외부 접근 완전 차단 (고보안) |

### 2.2 AI 에이전트 & 자동화

| 기능 | Claude | Gemini | ChatGPT | 이게 뭔데? |
|------|:---:|:---:|:---:|------|
| 코딩 에이전트 | Claude Code | Code Assist | Codex | AI가 코드를 작성/리뷰/수정 |
| 데스크톱 자동화 | Cowork | ✗ | Work (Local) | PC에서 파일 생성/실행 자동화 |
| 클라우드 태스크 | ✗ | Agent Designer | Work (Cloud) | 클라우드에서 리서치/분석 자동 실행 |
| 에이전트 직접 만들기 (노코드) | ✗ | ✓ | GPTs | 코딩 없이 나만의 AI 에이전트 제작 |
| 에이전트 마켓플레이스 | ✗ | ✓ | ✗ | 다른 사람이 만든 에이전트 설치 |
| Slack에 에이전트 배포 | ✗ | ✓ | ✓ | AI를 슬랙 채널에 상주 |
| 반복 업무 자동화 (Skills) | ✓ | ✗ | ✗ | "이 패턴으로 항상 해줘" 저장 |

### 2.3 외부 도구 연결

| 기능 | Claude | Gemini | ChatGPT | 이게 뭔데? |
|------|:---:|:---:|:---:|------|
| Google Drive | ✓ | ✓ | ✗ | 구글 드라이브 파일 검색/참조 |
| GitHub | ✓ | ✗ | ✓ | 코드 저장소 연결 |
| Slack | ✓ | ✓ | ✓ | 메신저 연동 |
| Microsoft 365 | ✓ | ✓ | ✓ | 이메일, 캘린더, Teams 등 |
| Jira / Confluence | ✗ | ✓ | ✗ | 프로젝트 관리 도구 |
| ServiceNow | ✗ | ✓ | ✗ | IT 서비스 관리 |
| Salesforce | ✗ | ✓ | ✗ | CRM(고객관계관리) |
| 커넥터 총 수 | 10개 내외 | 40개 이상 | 10개 내외(+GPT Actions) | 기본 제공 연결 수 |

### 2.4 검색 & 지식

| 기능 | Claude | Gemini | ChatGPT | 이게 뭔데? |
|------|:---:|:---:|:---:|------|
| 사내 문서 검색 | ✓ | ✓ (핵심 기능!) | ✓ | 회사 내부 문서에서 답을 찾음 |
| 권한 인식 검색 | ✗ | ✓ | ✗ | "이 문서는 A팀만 볼 수 있어" 반영 |
| 웹 검색 | ✓ | ✓ | ✓ | 인터넷에서 최신 정보 검색 |
| 심층 조사 (Deep Research) | ✓ | ✓ | ✓ | 긴 보고서를 자동 작성 |

### 2.5 관리자 도구

| 기능 | Claude | Gemini | ChatGPT | 이게 뭔데? |
|------|:---:|:---:|:---:|------|
| 역할 기반 접근 제어 | ✓ | ✓ (IAM) | ✓ (RBAC) | 역할별로 기능 제한 |
| 사용량 대시보드 | ✓ | ✓ (Looker) | ✓ | 누가 얼마나 쓰는지 시각화 |
| 감사 로그 | ✓ | ✓ | ✓ | 모든 활동 기록 |
| 비용 제어 | ✓ (Spend Limits) | ✓ (할당량) | ✓ (알림/한도) | 예산 초과 방지 |
| DLP/SIEM 파트너 연동 | ✗ | ✗ | ✓ (20개+) | 외부 보안 도구와 직접 연결 |

---

## 3. 아키텍처(시스템 구조) 비교

### 3.1 설치 환경

| 항목 | Claude | Gemini | ChatGPT |
|------|--------|--------|---------|
| **어디서 돌아가나요?** | Anthropic 클라우드 (SaaS) | Google Cloud (GCP 프로젝트 필요) | OpenAI 클라우드 (SaaS) |
| **별도 인프라 필요?** | 없음 | GCP 프로젝트 + API 활성화 필요 | 없음 |
| **코드로 배포 가능?** | 불가 | Terraform으로 가능 | 불가 |

> 💡 핵심 차이: Claude와 ChatGPT는 "가입하면 바로 쓰는" SaaS, Gemini는 "Google Cloud 위에 세팅하는" 방식입니다.

### 3.2 초기 설정 난이도

| 항목 | Claude | Gemini | ChatGPT |
|------|--------|--------|---------|
| 복잡도 | ⭐⭐ 낮음 | ⭐⭐⭐⭐ 높음 | ⭐⭐⭐ 중간 |
| 예상 소요 시간 | 1~2주 | 2~4주 | 1~3주 |
| 필요한 전문가 | SSO/SCIM 경험자 | GCP + IAM + 네트워킹 전문가 | SSO/SCIM + RBAC 설계자 |
| 유지보수 부담 | 낮음 | 중간~높음 (GCP 관리) | 낮음~중간 |

---

## 4. 비용 비교

| 항목 | Claude | Gemini | ChatGPT |
|------|--------|--------|---------|
| 기본 과금 | $22/시트/월 + 종량 | 에디션별 라이선스 (GCP 구독) | 시트 고정비 + 크레딧 종량 |
| 최소 계약 | 연간, 20석 | GCP 구독 | 영업팀 협의 |
| 코딩 에이전트 비용 | Chat+Code 시트 필요 + 사용량 | 에디션에 포함 (Standard 이상) | Codex Seat (종량만) |
| 숨은 비용 | Code 사용량 급증 가능 | GCP 인프라(VPC, Storage) 추가 | 크레딧 소비 예측 어려움 |
| 무료 시작 가능? | ✗ | GCP Free Trial 활용 가능 | ✗ |

---

## 5. 보안 인증 비교

| 인증 | Claude | Gemini | ChatGPT | 이게 뭔데? |
|------|:---:|:---:|:---:|------|
| SOC 2 | ✓ | ✓ | ✓ | 보안 관리 체계 감사 |
| ISO 27001 | ✓ | ✓ | ✗ | 국제 보안 표준 |
| HIPAA (의료) | ✓ | ✓ | ✗ | 의료정보 보호법 |
| FedRAMP (미국 정부) | ✗ | ✓ | ✗ | 미국 연방 클라우드 인증 |
| GDPR (유럽) | ✓ | ✓ | ✓ | 유럽 개인정보보호법 |
| DLP 파트너 수 | 없음 | 없음 | 20개 이상 | 정보유출 방지 도구 연동 |

---

## 6. 우리 회사엔 뭐가 맞을까? (의사결정 가이드)

### 6.1 이런 회사면 이 제품!

| 우리 회사 상황 | 추천 제품 | 이유 |
|---------------|----------|------|
| 이미 Google Cloud(GCP) 쓰고 있음 | **Gemini** | GCP와 자연스럽게 연동, VPC 보안 활용 |
| 개발팀 생산성이 최우선 | **Claude** | Claude Code 성능 우수, Cowork 자동화 |
| Microsoft 환경 + DLP/보안 도구 연동 필수 | **ChatGPT** | Purview, Netskope 등 20+ 파트너, Intune 지원 |
| 사내 문서 검색이 핵심 니즈 | **Gemini** | 권한 인식 검색, 40+ 커넥터 |
| 에이전트 개발 플랫폼이 필요 | **Gemini** | Agent Designer, A2A, Marketplace |
| 클라우드에 종속되고 싶지 않음 | **Claude 또는 ChatGPT** | SaaS라 GCP 프로젝트 불필요 |
| 빠르게 배포하고 싶음 (1~2주) | **Claude** | 설정 최소, SSO만 연결하면 시작 |
| Jira, ServiceNow, Salesforce 연결 필수 | **Gemini** | 40+ 커넥터 기본 제공 |
| 규제 산업 (의료/금융/정부) | 요건에 따라 다름 | HIPAA→Claude/Gemini, FedRAMP→Gemini, DLP→ChatGPT |

### 6.2 간단한 판단 플로우

```
Q1: Google Cloud를 이미 쓰고 있나요?
    ├── 예 → Gemini Enterprise를 우선 검토
    └── 아니요 → Q2로

Q2: 가장 중요한 게 뭔가요?
    ├── 사내 검색/에이전트 자동화 → Gemini
    ├── 개발자 코딩 생산성 → Claude
    ├── 범용 AI + DLP/보안 생태계 → ChatGPT
    └── 잘 모르겠음 → Q3로

Q3: 배포 속도가 중요한가요?
    ├── 빨리! (1~2주) → Claude 또는 ChatGPT
    └── 시간 있음, 제대로 → Gemini (2~4주)
```

### 6.3 여러 제품을 같이 쓰는 경우

| 조합 | 언제 이렇게 하나요? |
|------|-------------------|
| Gemini + Claude | 사내 검색은 Gemini, 개발팀 코딩은 Claude Code |
| ChatGPT + Claude | 일반 부서는 ChatGPT, 개발팀은 Claude Code |
| Gemini + ChatGPT | GCP 인프라 검색은 Gemini, 비개발 부서 범용 AI는 ChatGPT |

**⚠️ 여러 제품 도입 시 주의:**
- 각 제품마다 **SSO 설정을 별도**로 해야 함
- 각 제품의 **보안 정책도 따로** 관리
- 직원들이 **"언제 어떤 도구를 쓸지" 혼동**할 수 있으므로 명확한 가이드 필요
- 비용 모니터링도 **각각** 해야 함

---

## 7. 참고 자료

| 제품 | 가장 중요한 문서 3개 |
|------|-------------------|
| **Claude** | [관리자 가이드](https://claude.com/resources/tutorials/claude-enterprise-administrator-guide), [Enterprise 개요](https://claude.com/solutions/enterprise), [Trust Center](https://trust.anthropic.com/) |
| **Gemini** | [핵심 개념](https://docs.cloud.google.com/gemini/enterprise/docs/concepts), [에디션 비교](https://docs.cloud.google.com/gemini/enterprise/docs/editions), [보안 개요](https://docs.cloud.google.com/gemini/enterprise/docs/security-overview) |
| **ChatGPT** | [Enterprise 소개](https://help.openai.com/en/articles/8265053), [Admin 퀵스타트](https://help.openai.com/en/articles/20001264), [Compliance](https://help.openai.com/en/articles/9261474) |
