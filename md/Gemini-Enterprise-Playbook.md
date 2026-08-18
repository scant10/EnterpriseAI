# Gemini Enterprise 파트너 아키텍트 플레이북

> 작성 기준: Google Cloud 공식 문서 (2026년 8월 기준)
> 대상: Gemini Enterprise 도입 고객을 상대로 아키텍팅 및 구축 업무를 수행하는 파트너 아키텍트
> 💡 이 문서는 AI나 클라우드에 익숙하지 않은 분도 이해할 수 있도록 주요 용어를 풀어서 설명합니다.

---

## 1. 제품 개요

### 1.1 Gemini Enterprise란?

Gemini Enterprise는 **Google Cloud 위에 만들어진 "회사 전용 AI 검색 + 어시스턴트 + 에이전트 플랫폼"**입니다.

쉽게 말해:
- 회사 내부 문서, 이메일, 프로젝트 데이터를 AI가 검색하고 답변해주는 **"똑똑한 사내 검색엔진"**
- 거기에 더해, AI가 직접 일을 처리하는 **"에이전트(AI 직원)"**도 만들 수 있는 플랫폼

> 비유: Google 검색이 "인터넷 전체를 검색"하는 거라면, Gemini Enterprise는 "우리 회사 내부만 검색"하는 AI입니다.
> 거기에 "검색한 결과를 바탕으로 직접 업무도 처리"하는 에이전트 기능이 추가된 것.

### 1.2 핵심 개념 (이 용어만 알면 됩니다)

| 용어 | 쉬운 설명 | 비유 |
|------|----------|------|
| **데이터 소스** | AI가 검색할 수 있도록 연결하는 회사 도구들 (Google Drive, Jira, Confluence 등) | 도서관에 책을 가져다 놓는 것 |
| **데이터 스토어** | 연결된 데이터가 정리되어 저장되는 공간 | 도서관의 서가 |
| **앱** | 사용자에게 검색·답변·에이전트를 제공하는 단위 | 도서관의 검색 키오스크 |
| **어시스턴트** | 앱 안의 채팅 인터페이스. 질문하면 회사 데이터 기반으로 답변 | 사서에게 질문하는 것 |
| **작업 (Actions)** | 어시스턴트가 "대신 해주는" 동작 (캘린더 일정 생성, Jira 티켓 수정 등) | 사서가 책을 빌려주는 것 |
| **에이전트** | 복잡한 업무를 자동으로 처리하는 AI 프로그램 | 전문 비서 |
| **애널리틱스** | 사용 현황을 보여주는 대시보드 | 도서관 이용 통계 |

### 1.3 에디션 (요금제) 비교

| 항목 | Standard | Plus | Frontline | Business |
|------|----------|------|-----------|----------|
| 사용 인원 | 1~500명 | 1명 이상 | 1명 이상 | 150명 이상(Standard/Plus 필요) |
| 공용 저장 공간 | 25GB | 30GB | 75GB | 2GB |
| 외부 도구 연결 | 전체 가능 | 전체 가능 | 전체 가능 | 일부만 |
| 이미지/동영상 생성 | ✓ | ✓ | ✗ | ✗ |
| 딥 리서치 (심층 조사) | ✓ | ✓ | ✗ | ✗ |
| 에이전트 직접 만들기 | ✓ | ✓ | ✗ | ✗ |
| 에이전트 마켓플레이스 | ✓ | ✓ | ✓ | ✓ |
| 코딩 도우미 (Code Assist) | ✓ | ✓ | ✗ | ✗ |

> 💡 쉽게 정리하면: **Standard**가 기본, **Plus**는 최신 모델 우선 접근이 추가, **Frontline**은 현장직(콜센터 등)용, **Business**는 소규모 기본.

**참고 문서**: [에디션 비교](https://docs.cloud.google.com/gemini/enterprise/docs/editions)

---

## 2. 아키텍처 (시스템 구조)

### 2.1 전체 흐름 (큰 그림)

```
직원이 접속
    ↓
인증 (회사 계정으로 본인 확인)
    ↓
Google Cloud 프로젝트 안의 Gemini Enterprise 앱
    ↓
앱이 데이터 스토어에서 정보를 찾아 답변
    ↓
사용자는 여러 채널로 접근 가능:
    ├── 웹 브라우저
    ├── Chrome 브라우저 사이드바
    ├── Slack 메신저
    └── 모바일 앱
```

> ⚠️ **중요**: Gemini Enterprise는 Google Cloud(GCP) 위에서 동작합니다. 따라서 **GCP 프로젝트가 반드시 필요**합니다. Claude나 ChatGPT Enterprise와 다른 점입니다.

### 2.2 로그인과 사용자 관리

| 용어 | 쉬운 설명 |
|------|----------|
| **직원 ID 제휴 (WIF)** | 회사가 이미 쓰고 있는 인증 시스템(Okta, Azure AD 등)으로 GCP에 로그인하는 방법. Google 계정 없이도 가능! |
| **Google Identity** | Google Workspace(구 G Suite)를 쓰는 회사라면 구글 계정으로 바로 로그인 |
| **IAM (Identity and Access Management)** | "누가 뭘 할 수 있는지" 권한을 관리하는 Google Cloud의 핵심 기능 |

> 💡 **핵심 포인트**: Google Workspace가 없는 회사도 "직원 ID 제휴(WIF)"로 기존 Okta, Azure AD 등을 연결하면 사용 가능합니다.

**⚠️ 보안 주의**: 직원 ID 풀 관리자 역할은 사용자 위장(impersonation) 위험이 있으므로, 반드시 신뢰할 수 있는 소수에게만 부여하세요.

**참고 문서**: [ID 공급업체 구성](https://docs.cloud.google.com/gemini/enterprise/docs/configure-identity-provider), [IAM 역할](https://docs.cloud.google.com/gemini/enterprise/docs/access-control)

### 2.3 보안 기능

| 기능 | 쉬운 설명 |
|------|----------|
| **VPC 서비스 제어** | "이 울타리 안에서만 데이터가 오갈 수 있다"는 네트워크 경계. 데이터 유출 방지의 핵심 |
| **CMEK (고객 관리 암호화 키)** | 데이터를 암호화하는 열쇠를 Google이 아닌 **우리 회사가 직접 관리**. 열쇠를 없애면 Google도 데이터를 못 봄 |
| **비공개 UI 액세스** | Gemini Enterprise를 인터넷 없이 회사 내부 네트워크에서만 접근하도록 설정 |
| **Model Armor** | AI에게 나쁜 질문(프롬프트 주입 등)을 차단하는 보호막 |
| **액세스 투명성** | Google 직원이 우리 데이터에 접근하면 자동으로 로그가 남음 |

**참고 문서**: [보안 개요](https://docs.cloud.google.com/gemini/enterprise/docs/security-overview), [VPC-SC](https://docs.cloud.google.com/gemini/enterprise/docs/use-vpc-service-controls)

### 2.4 시작하려면 뭘 켜야 하나요? (필수 API)

Google Cloud에서는 기능을 쓰려면 해당 "API를 활성화"해야 합니다:
- Agent Platform API (구 Vertex AI API, 엔드포인트: `aiplatform.googleapis.com`)
- Gemini Enterprise (Discovery Engine) API
- Cloud Storage API
- Identity and Access Management API

> 💡 "API 활성화"란? 스위치를 켜는 것과 같습니다. "이 기능 쓸게요"라고 Google Cloud에 알리는 것.
> ⚠️ Console 라이브러리에서 "Vertex AI"로 검색하면 안 나올 수 있습니다. **"Agent Platform"**으로 검색하세요.

### 2.5 배포 방법 3가지

| 방법 | 쉬운 설명 | 추천 대상 |
|------|----------|----------|
| **Google Cloud Console** | 웹 화면에서 클릭으로 설정 | 처음 해보는 경우, 소규모 |
| **Terraform** | 코드로 인프라를 자동 배포 | 대규모, 반복 배포, DevOps 팀 |
| **gcloud CLI** | 명령어로 설정 | 자동화 스크립트 |

**참고**: [Terraform 배포 가이드](https://medium.com/google-cloud/deploying-gemini-enterprise-using-terraform-79677d97c574)

---

## 3. 배포 가이드 (어떻게 도입하나요?)

### Phase 1: 기술 설정 (인프라 준비)

| 순서 | 할 일 | 왜 필요한가요? |
|------|-------|--------------|
| 1 | GCP 프로젝트 생성 | Gemini Enterprise가 살 "집"을 마련 |
| 2 | 필수 API 4개 활성화 | 기능 스위치 켜기 |
| 3 | 인증 설정 (WIF 또는 Google ID) | 직원들이 로그인할 수 있게 |
| 4 | IAM 역할 배정 | 누가 관리자고 누가 사용자인지 결정 |
| 5 | VPC 서비스 제어 설정 | 데이터가 밖으로 새지 않도록 울타리 치기 |
| 6 | CMEK 설정 (필요 시) | 암호화 열쇠를 우리가 관리하고 싶을 때 |
| 7 | 데이터 소스 연결 | 검색할 데이터(구글 드라이브, Jira 등)를 연결 |
| 8 | 앱 생성 | 사용자에게 검색/어시스턴트를 제공할 "앱" 만들기 |
| 9 | 어시스턴트 구성 | 채팅 응답 스타일, 프롬프트 칩 등 설정 |
| 10 | 클라이언트 배포 | 웹 앱, Chrome, Slack, 모바일 중 어디서 쓸지 결정 |

**참고 문서**: [빠른 시작](https://docs.cloud.google.com/gemini/enterprise/docs/quickstart-gemini-enterprise)

### Phase 2: 변화 관리 & 런칭

| 할 일 | 쉬운 설명 |
|-------|----------|
| 이해관계자 모으기 | "이 프로젝트의 오너는 누구? IT 보안은? 사업부 스폰서는?" |
| 파일럿 팀 선정 | 가장 효과가 클 팀부터 먼저 (예: 고객지원팀의 내부 검색) |
| 성공 지표 정의 | "검색 정확도 80% 이상", "어시스턴트 만족도 4점 이상" |
| 런칭 공지 | 직원들에게 "이런 도구 나왔고, 이렇게 쓰면 됩니다" 안내 |

### Phase 3: 교육

| 대상 | 뭘 가르치나요? |
|------|-------------|
| 관리자 | GCP Console에서 앱/데이터스토어/에이전트 관리하는 법 |
| 일반 직원 | 어시스턴트에서 검색하고, 작업 지시하는 법 |
| 개발자 | Agent Designer로 에이전트 만드는 법, A2A 프로토콜 |

### Phase 4: 확산

| 할 일 | 쉬운 설명 |
|-------|----------|
| 데이터 소스 추가 | 처음엔 2~3개만 연결 → 점차 늘려가기 |
| 에이전트 확장 | 자동화할 업무를 찾아 에이전트 추가 개발 |
| 정기 모니터링 | Looker 대시보드로 사용량/검색 품질 확인 |
| 검색 품질 개선 | 검색 결과가 이상하면 설정(부스트, 필터) 조정 |

---

## 4. 거버넌스 & 컴플라이언스

### 4.1 데이터 보호

| 질문 | 답변 |
|------|------|
| 우리 데이터로 AI를 학습하나요? | **아니요.** Google Cloud 데이터 처리 약관에 따라 고객 데이터를 모델 학습에 사용하지 않습니다 |
| 데이터 삭제를 요청하면? | 요청 후 60일 이내 삭제 |
| 데이터 암호화는? | 기본 암호화 제공 + CMEK(고객 관리 키)로 직접 키 관리 가능 |
| 데이터가 어디에 저장되나요? | Location(위치) 설정으로 특정 지역에만 저장 가능 |

### 4.2 권한 관리 (IAM)

| 수준 | 역할 예시 | 쉬운 설명 |
|------|----------|----------|
| 조직 수준 | Organization Admin | 회사 전체 GCP를 관리하는 최고 관리자 |
| 프로젝트 수준 | Discovery Engine Admin | Gemini Enterprise 앱/데이터를 관리하는 담당자 |
| 앱 수준 | Viewer / Editor | 특정 앱만 볼 수 있거나 / 수정할 수 있는 사람 |

### 4.3 감사와 모니터링

| 도구 | 쉬운 설명 |
|------|----------|
| **Cloud 감사 로그** | "누가 뭘 설정하고 변경했는지" 자동 기록 |
| **사용 감사 로그** | "사용자가 어떤 검색을 했는지" 추적 |
| **액세스 투명성** | "Google 직원이 우리 데이터에 접근했는지" 확인 |
| **Trace & Span** | 요청이 시스템 안에서 어떻게 흘러갔는지 추적 (성능 분석용) |

### 4.4 보안 인증

Google Cloud의 인증을 그대로 활용:
- SOC 1/2/3, ISO 27001/27017/27018
- FedRAMP (미국 정부용 클라우드 인증)
- 기타 Google Cloud가 보유한 모든 규정 준수 인증

**참고 문서**: [규정 준수 인증](https://docs.cloud.google.com/gemini/enterprise/docs/compliance-security-controls)

---

## 5. 통합 (다른 도구와 연결하기)

### 5.1 연결 가능한 데이터 소스 (40개 이상!)

**Google 서비스:**
- Google Drive, Gmail, Google Calendar, Cloud Storage

**외부 서비스 (주요 예시):**

| 분류 | 서비스 |
|------|--------|
| 프로젝트/협업 | Jira Cloud, Confluence, Slack, Microsoft 365 |
| 서비스 관리 | ServiceNow |
| CRM/영업 | Salesforce |
| 고객 지원 | Zendesk |
| 클라우드 스토리지 | AWS S3, Azure Blob Storage |
| 데이터베이스 | BigQuery, Cloud SQL |

> 💡 특징: Gemini Enterprise는 3개 제품 중 **기본 제공 커넥터가 가장 많습니다** (40개 이상). 특히 Jira, ServiceNow, Salesforce 같은 엔터프라이즈 도구 연결이 강점.

### 5.2 에이전트 (AI가 직접 일하는 기능)

| 유형 | 쉬운 설명 |
|------|----------|
| **Agent Gallery** | 이미 만들어진 에이전트를 골라 바로 쓰기 (앱스토어 같은 것) |
| **Agent Designer** | 코딩 없이 클릭으로 나만의 에이전트 만들기 |
| **코드 에이전트** | 개발자가 코드로 복잡한 에이전트 직접 개발 |
| **Marketplace 에이전트** | Google Cloud Marketplace에서 서드파티가 만든 에이전트 구매/설치 |
| **A2A 에이전트** | 에이전트끼리 서로 대화하며 협력하는 구조 |

### 5.3 사용자가 접근하는 방법

| 채널 | 설명 |
|------|------|
| 웹 앱 | 브라우저에서 Gemini Enterprise URL로 접속 |
| Chrome 사이드바 | Chrome 브라우저 옆에 항상 떠 있는 AI 패널 |
| Slack 앱 | 슬랙 채널에서 바로 질문/검색 |
| 모바일 앱 | 스마트폰에서 사용 |

---

## 6. 비용 관리

### 6.1 과금 방식

- 에디션(Standard/Plus/Frontline/Business)별 **라이선스 구독** 방식
- Google Cloud 구독 계약 기반
- 할당량 초과 시 추가 요금(Overage) 발생 가능

### 6.2 할당량이란?

각 에디션에는 "이만큼까지 쓸 수 있다"는 한도가 있습니다:
- 저장 공간 (예: Standard = 25GB)
- API 호출 횟수
- 동시 사용자 수 등

한도를 넘기면 추가 과금되므로, 미리 모니터링하는 것이 중요합니다.

### 6.3 모니터링 도구

| 도구 | 쉬운 설명 |
|------|----------|
| Looker 대시보드 | 사용량, 검색 품질, 사용자 참여를 시각적으로 보여주는 화면 |
| Cloud Monitoring | GCP 전체 시스템 상태 모니터링 |
| Cloud Logging | 에러/경고 로그 확인 |

**참고 문서**: [할당량 및 초과 사용량](https://docs.cloud.google.com/gemini/enterprise/docs/overages), [애널리틱스](https://docs.cloud.google.com/gemini/enterprise/docs/view-analytics)

---

## 7. 어떤 부서에서 어떻게 쓸 수 있나요?

### 7.1 부서별 활용

| 부서 | 이렇게 쓸 수 있어요 |
|------|-------------------|
| **모든 부서** | 회사 내부 문서 검색, 정책 확인, FAQ 답변 |
| **IT/DevOps** | 기술 문서 검색, 트러블슈팅 가이드, 장애 대응 매뉴얼 |
| **고객 지원** | 고객 질문에 대한 답변 검색, 응대 스크립트 자동 생성 |
| **영업** | 고객사 정보 검색, 제안서 템플릿, 경쟁사 분석 |
| **HR** | 사내 규정 검색, 신입 온보딩 안내, FAQ 자동 응답 |

### 7.2 에이전트 활용 시나리오

| 시나리오 | 어떻게 동작하나요? |
|----------|-----------------|
| **IT 헬프데스크** | 직원이 "프린터가 안 돼요" → 에이전트가 매뉴얼 검색 후 답변 + ServiceNow 티켓 자동 생성 |
| **프로젝트 관리** | "이번 주 우리 팀 Jira 상태 알려줘" → 에이전트가 Jira 데이터를 읽어 요약 |
| **미팅 후속** | "오늘 회의에서 나온 할 일 정리해줘" → 캘린더+이메일 기반으로 액션 아이템 생성 |
| **데이터 분석** | "지난달 매출 top 10 고객 알려줘" → BigQuery에서 데이터 가져와 답변 |

---

## 8. PoC 템플릿 (시범 운영 계획표)

### 8.1 기본 정보

| 항목 | 내용 |
|------|------|
| 목적 | "Gemini Enterprise가 우리 회사 검색/자동화에 도움이 되는지" 검증 |
| 기간 | 2~4주 |
| 전제 조건 | Google Cloud 계정, 결제 설정, 연결할 데이터 소스 접근 권한 |

### 8.2 빠른 PoC (2주)

| 주차 | 뭘 하나요? |
|------|-----------|
| **1주차** | GCP 프로젝트 설정, API 활성화, 인증 연결, 데이터 소스 1~2개 연결, 앱 생성 |
| **2주차** | 테스트 사용자 접근, 검색 품질 테스트, 피드백, "도입할까?" 판단 |

### 8.3 충분한 PoC (4주)

| 주차 | 뭘 하나요? |
|------|-----------|
| **1주차** | 인프라 설정 (프로젝트, API, IAM, VPC-SC, 인증) |
| **2주차** | 데이터 소스 3~5개 연결, 혼합 검색 구성, 어시스턴트 튜닝 |
| **3주차** | 사용자 온보딩, 에이전트 1~2개 빌드, 작업(Actions) 테스트 |
| **4주차** | 검색 품질 평가, 보안 리뷰, 비용 분석, 확대 계획 |

### 8.4 성공/실패 판단 기준

| 측정 항목 | 목표 |
|-----------|------|
| 검색 정확도 | 상위 5개 결과 중 관련 문서 80% 이상 |
| 사용자 만족도 | 5점 만점에 4점 이상 |
| 에이전트 작업 성공률 | 90% 이상 |
| 주간 활성 사용률 | 파일럿 그룹의 60% 이상 |
| 데이터 동기화 오류 | 5% 미만 |

### 8.5 PoC 결과물

- 아키텍처 구성 문서 (뭘 어떻게 설정했는지)
- 검색 품질 평가 보고서
- 사용자 피드백 요약
- 예상 월별 비용 분석
- "도입한다/안 한다" 판단 + 전사 확대 로드맵

---

## 9. FAQ & 트러블슈팅

### 9.1 도입 전 자주 묻는 질문

**Q: Google Workspace(구 G Suite)가 꼭 있어야 하나요?**
> A: 아니요! 직원 ID 제휴(WIF)를 쓰면 기존 Okta, Azure AD 등으로도 로그인 가능합니다.

**Q: 우리는 이미 GCP를 쓰고 있는데, 별도 프로젝트가 필요한가요?**
> A: 권장은 별도 프로젝트입니다. 하지만 기존 프로젝트에 API 활성화해서 쓸 수도 있어요.

**Q: 회사 내부 서버(온프레미스)에 있는 데이터도 연결되나요?**
> A: 네. VPC 네트워크를 통한 비공개 연결로 온프레미스 시스템에도 접근 가능합니다.

**Q: 데이터가 AI 학습에 쓰이나요?**
> A: 아니요. Google Cloud 데이터 처리 약관에 따라 고객 데이터를 모델 학습에 사용하지 않습니다.

### 9.2 설정할 때 흔히 겪는 문제

| 증상 | 원인 | 해결 방법 |
|------|------|----------|
| 로그인이 안 돼요 (WIF) | 인증 설정(Issuer URI, Client ID) 불일치 | IdP 설정과 GCP WIF 풀 설정 대조 확인 |
| 데이터가 안 검색돼요 | 색인 생성 중 (큰 데이터는 수 시간 소요) | Cloud Logging에서 진행 상황 확인, 기다리기 |
| 검색 결과가 아예 없어요 | 앱에 데이터 스토어가 연결 안 됨 | Console에서 앱 > 데이터 스토어 연결 확인 |
| VPC-SC 에러 발생 | 서비스 경계에 Discovery Engine API 미포함 | 경계 정책에 해당 API 추가 |
| 커넥터 동기화 실패 | OAuth 토큰 만료 또는 권한 부족 | Cloud Logging 확인 후 커넥터 재인증 |

### 9.3 운영 중 문제 해결

**검색 결과가 이상해요:**
1. 서빙 컨트롤(부스트/필터)로 특정 결과 우선순위 조정
2. 필드 설정에서 "검색 대상 필드"를 올바르게 지정
3. 어시스턴트의 맞춤 프리앰블로 답변 스타일 조정

**데이터 동기화가 느려요:**
- 초기 색인 생성은 데이터 볼륨에 따라 수 시간 걸릴 수 있음
- 이후에는 증분(변경분만) 동기화로 빨라짐
- 수동 새로고침도 가능

---

## 10. 참고 자료 모음

### 공식 문서
| 자료 | 링크 |
|------|------|
| 제품 개요 | https://docs.cloud.google.com/gemini/enterprise/docs |
| 핵심 개념 | https://docs.cloud.google.com/gemini/enterprise/docs/concepts |
| 빠른 시작 | https://docs.cloud.google.com/gemini/enterprise/docs/quickstart-gemini-enterprise |
| 에디션 비교 | https://docs.cloud.google.com/gemini/enterprise/docs/editions |
| 보안 개요 | https://docs.cloud.google.com/gemini/enterprise/docs/security-overview |
| API 문서 | https://docs.cloud.google.com/gemini/enterprise/docs/apis |
| 릴리스 노트 | https://docs.cloud.google.com/gemini/enterprise/docs/release-notes |
| Agent Platform | https://docs.cloud.google.com/gemini-enterprise-agent-platform |

### 아키텍처 참고
| 자료 | 링크 |
|------|------|
| RAG 참조 아키텍처 | https://docs.cloud.google.com/architecture/rag-genai-gemini-enterprise-vertexai |
| 멀티 에이전트 네트워킹 | https://docs.cloud.google.com/architecture/multi-agent-private-networking-patterns |
| Terraform 배포 | https://medium.com/google-cloud/deploying-gemini-enterprise-using-terraform-79677d97c574 |

### 도움이 필요할 때
| 채널 | 링크 |
|------|------|
| Google Cloud 교육 | https://cloud.google.com/learn/training/ |
| 아키텍처 센터 | https://docs.cloud.google.com/architecture/ |
| 지원 허브 | https://cloud.google.com/support-hub/ |
| 커뮤니티 포럼 | https://discuss.google.dev/c/google-cloud/14/ |
