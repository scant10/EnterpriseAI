# Gemini Enterprise 파트너 엔지니어 실행 가이드

> 이 문서는 파트너 엔지니어가 고객사에 Gemini Enterprise를 구축할 때,
> 별도 문서를 찾아보지 않고 이 파일만 보고 작업을 완료할 수 있도록 작성되었습니다.

---

## 1. 사전 수집 체크리스트 (고객에게 받을 것)

### 1.1 필수 수집 항목

| # | 항목 | 예시 | 확인 |
|---|------|------|:---:|
| 1 | GCP Organization ID | `123456789012` | ☐ |
| 2 | 사용할 GCP 프로젝트 ID (또는 신규 생성 여부) | `company-gemini-prod` | ☐ |
| 3 | 결제 계정 ID | `01ABCD-EFGH-IJKLMN` | ☐ |
| 4 | IdP 종류 | Okta / Azure AD / Google Workspace | ☐ |
| 5 | IdP OIDC 설정 정보 (Issuer URI, Client ID) | 아래 상세 참고 | ☐ |
| 6 | 예상 사용자 수 | 300명 | ☐ |
| 7 | 에디션 선택 | Standard / Plus / Frontline | ☐ |
| 8 | 연결할 데이터 소스 | Google Drive, Jira, Confluence, SharePoint | ☐ |
| 9 | 데이터 저장 위치 요건 | global / us / eu | ☐ |
| 10 | 보안 요건 | VPC-SC, CMEK, 비공개 접근 여부 | ☐ |
| 11 | GCP 프로젝트 Owner 권한 가진 담당자 | admin@company.com | ☐ |
| 12 | 서드파티 커넥터 인증 정보 | Jira OAuth Client ID/Secret 등 | ☐ |

### 1.2 IdP별 추가 수집

**Okta:**
- Okta 도메인 (예: `company.okta.com`)
- OIDC 앱 생성 후: Client ID, Issuer URI (`https://company.okta.com/oauth2/default`)

**Azure AD (Entra ID):**
- Tenant ID
- 앱 등록 후: Client ID, Issuer URI (`https://login.microsoftonline.com/TENANT_ID/v2.0`)

**Google Workspace:**
- 별도 WIF 불필요 (Google Identity로 직접 인증)
- Super Admin 연락처만 확보

---

## 2. 전체 아키텍처 다이어그램

> 📎 draw.io 파일: [gemini-enterprise-architecture.drawio](gemini-enterprise-architecture.drawio)
> VS Code에서 Draw.io Integration 확장 또는 https://app.diagrams.net 에서 열 수 있습니다.

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  Google Cloud Project                                                        │
│  ┌────────────────────────────────────────────────────────────────────────┐ │
│  │  VPC Service Controls 경계                                              │ │
│  │                                                                         │ │
│  │    ┌───────────────────────┐       ┌──────────────┐                    │ │
│  │    │  Gemini Enterprise App │──────▶│  Cloud KMS   │                    │ │
│  │    │  (어시스턴트+검색+에이전트) │       │  (CMEK 암호화) │                    │ │
│  │    └───────┬───┬───┬───────┘       └──────────────┘                    │ │
│  │            │   │   │               ┌──────────────┐                    │ │
│  │            ▼   ▼   ▼          ────▶│ Cloud Logging │                    │ │
│  │    ┌───────┐┌──────┐┌────────┐    │ (감사 로그)    │                    │ │
│  │    │Data   ││Data  ││Data    │    └──────────────┘                    │ │
│  │    │Store  ││Store ││Store   │                                         │ │
│  │    │Google ││Jira/ ││Share-  │    ┌──────────────┐                    │ │
│  │    │Drive  ││Confl.││Point   │    │ VPC Network  │                    │ │
│  │    └───┬───┘└──┬───┘└───┬────┘    │ (비공개 접근)  │                    │ │
│  │        │       │        │          └──────────────┘                    │ │
│  └────────┼───────┼────────┼──────────────────────────────────────────────┘ │
└───────────┼───────┼────────┼────────────────────────────────────────────────┘
            │       │        │
     ┌──────┴──┐ ┌──┴──┐ ┌──┴────────┐
     │ Google  │ │Jira │ │SharePoint │     ← 외부 데이터 소스
     │ Drive   │ │Cloud│ │/Salesforce│       (커넥터로 연결)
     └─────────┘ └─────┘ └───────────┘

▲ 사용자 접근 흐름:
  직원 → IdP(Okta/Azure AD) → WIF(OIDC 인증) → IAM(권한 확인) → Gemini App
         ① 로그인 요청       ② OIDC 인증       ③ 권한 확인      ④ 검색/질문

▲ 보안 레이어:
  • VPC-SC: 데이터가 프로젝트 밖으로 나가지 못하는 울타리
  • CMEK: 저장 데이터를 고객 관리 키로 암호화
  • Cloud Logging: 모든 활동 감사 기록
  • VPC Network: 온프레미스 시스템과 비공개 연결
```

### 다이어그램에서 엔지니어가 구성하는 영역

| 영역 | 엔지니어 작업 | 해당 섹션 |
|------|-------------|----------|
| IdP → WIF | OIDC Provider 연결 | 아래 2.2절 |
| IAM | 역할 바인딩 | 아래 2.3절 |
| Gemini App | 앱 생성 + 데이터스토어 연결 | 3절 |
| Data Stores | 생성 + 커넥터 연결 | 3절 |
| VPC-SC | 서비스 경계 설정 | 4.1절 |
| Cloud KMS | CMEK 키 생성 | 4.2절 |
| Cloud Logging | 감사 로그 활성화 | 4.3절 |
| 클라이언트 | 웹/Chrome/Slack/모바일 배포 | 5절 |

---

## 3. 인프라 설정 (Day 1~3)

### 2.1 GCP 프로젝트 및 API 활성화

```bash
# GCP 로그인
gcloud auth login
gcloud auth application-default login

# 프로젝트 설정 (기존 프로젝트 사용 시)
gcloud config set project PROJECT_ID

# 또는 새 프로젝트 생성
gcloud projects create PROJECT_ID --name="Gemini Enterprise" --organization=ORG_ID
gcloud billing projects link PROJECT_ID --billing-account=BILLING_ACCOUNT_ID

# 필수 API 활성화 (4개)
# ⚠️ Vertex AI API → Agent Platform API로 이름 변경됨 (엔드포인트 동일)
gcloud services enable discoveryengine.googleapis.com \
  aiplatform.googleapis.com \
  storage.googleapis.com \
  iam.googleapis.com \
  --project=PROJECT_ID
```

**확인 방법:**
```bash
gcloud services list --enabled --project=PROJECT_ID | grep -E "discovery|aiplatform|storage|iam"
# 4개 모두 표시되면 성공
```

---

### 2.2 직원 ID 제휴 (WIF) 설정

> Google Workspace를 사용하는 고객은 이 단계 건너뛰기 (Google Identity로 바로 인증)

#### Step 1: Workforce Identity Pool 생성

```bash
gcloud iam workforce-pools create gemini-enterprise-pool \
  --organization=ORG_ID \
  --location=global \
  --display-name="Gemini Enterprise Users" \
  --description="Gemini Enterprise 사용자 인증 풀"
```

#### Step 2: OIDC Provider 추가

**Okta 기준:**
```bash
gcloud iam workforce-pools providers create-oidc okta-provider \
  --workforce-pool=gemini-enterprise-pool \
  --location=global \
  --issuer-uri="https://COMPANY.okta.com/oauth2/default" \
  --client-id="YOUR_OKTA_CLIENT_ID" \
  --attribute-mapping="google.subject=assertion.sub,google.display_name=assertion.name,google.groups=assertion.groups" \
  --web-sso-response-type="CODE" \
  --web-sso-assertion-claims-behavior="MERGE_USER_INFO_OVER_ID_TOKEN_CLAIMS"
```

**Azure AD 기준:**
```bash
gcloud iam workforce-pools providers create-oidc azure-provider \
  --workforce-pool=gemini-enterprise-pool \
  --location=global \
  --issuer-uri="https://login.microsoftonline.com/TENANT_ID/v2.0" \
  --client-id="YOUR_AZURE_CLIENT_ID" \
  --attribute-mapping="google.subject=assertion.sub,google.display_name=assertion.name,google.groups=assertion.groups" \
  --web-sso-response-type="CODE" \
  --web-sso-assertion-claims-behavior="MERGE_USER_INFO_OVER_ID_TOKEN_CLAIMS"
```

**확인 방법:**
```bash
gcloud iam workforce-pools providers describe okta-provider \
  --workforce-pool=gemini-enterprise-pool \
  --location=global
# state: ACTIVE 이면 성공
```

---

### 2.3 IAM 역할 바인딩

```bash
# 관리자 권한 부여
gcloud projects add-iam-policy-binding PROJECT_ID \
  --member="user:admin@company.com" \
  --role="roles/discoveryengine.agentspaceAdmin"

# 일반 사용자 권한 (WIF 풀 전체에 부여)
gcloud projects add-iam-policy-binding PROJECT_ID \
  --member="principalSet://iam.googleapis.com/locations/global/workforcePools/gemini-enterprise-pool/group/all-employees" \
  --role="roles/discoveryengine.agentspaceUser"
```

**확인 방법:**
```bash
gcloud projects get-iam-policy PROJECT_ID --format=json | grep -A2 "agentspace"
```

---

## 3. 앱 및 데이터 스토어 생성 (Day 3~5)

### 3.1 데이터 스토어 생성

**방법 A: Google Cloud Console (UI)**
1. https://console.cloud.google.com/gen-app-builder 접속
2. 프로젝트 선택
3. "Data Stores" > "Create Data Store"
4. 설정:
   - Location: `global` (또는 고객 요건에 따라 `us`, `eu`)
   - Data Store ID: `company-docs`
   - Display Name: `회사 문서`
   - Industry: `Generic`

**방법 B: Terraform (코드)**
```bash
cd terraform/gemini-enterprise
vi terraform.tfvars   # 설정값 수정
terraform init
terraform plan
terraform apply
```

**방법 C: gcloud CLI**
```bash
# 현재 gcloud CLI에 직접 data store 생성 명령은 없으므로
# REST API 또는 Terraform 사용 권장
```

**확인 방법:** Console > Discovery Engine > Data Stores에 생성된 스토어 표시

---

### 3.2 데이터 소스 연결

#### Google Drive 연결

1. Console > Gemini Enterprise > Data Stores > "Connect Data Source"
2. "Google Drive" 선택
3. Google Workspace Customer ID 입력
4. 연결할 범위 설정 (전체 Drive 또는 특정 OU)
5. "Create" 클릭 → 초기 색인 시작 (데이터 양에 따라 수 시간 소요)

**확인 방법:**
```bash
# Cloud Logging에서 색인 진행 확인
gcloud logging read 'resource.type="discovery_engine_data_store"' \
  --project=PROJECT_ID --limit=10
```

#### Jira Cloud 연결 (Terraform)

`terraform.tfvars`에서:
```hcl
enable_jira_connector = true
jira_config = {
  collection_id   = "jira-collection"
  display_name    = "Jira Cloud"
  instance_uri    = "https://company.atlassian.net"
  client_id       = "실제_CLIENT_ID"
  client_secret   = "실제_CLIENT_SECRET"
  entity_name     = "issues"
  refresh_seconds = "7200s"
}
```
```bash
terraform plan
terraform apply
```

**확인 방법:** Console > Data Stores에서 Jira 데이터 스토어 표시 + 동기화 상태 확인

---

### 3.3 앱 생성 및 데이터 스토어 연결

1. Console > Gemini Enterprise > Apps > "Create App"
2. App type: "Chat" 선택
3. Display Name: `Gemini Enterprise Search`
4. 데이터 스토어 연결: 위에서 만든 스토어 모두 선택 (혼합 검색)
5. "Create" 클릭

**확인 방법:** 앱 상세 화면에서 연결된 Data Stores 목록 확인

---

## 4. 보안 설정 (Day 5~7)

### 4.1 VPC 서비스 제어 (선택 — 고보안 고객용)

> 목적: 데이터가 GCP 프로젝트 밖으로 유출되지 않도록 네트워크 경계 설정

```bash
# Access Policy 생성 (조직에 처음 설정하는 경우)
gcloud access-context-manager policies create \
  --organization=ORG_ID \
  --title="Gemini Enterprise Policy"

# 서비스 경계 생성
gcloud access-context-manager perimeters create gemini-perimeter \
  --policy=POLICY_ID \
  --title="Gemini Enterprise Perimeter" \
  --resources="projects/PROJECT_NUMBER" \
  --restricted-services="discoveryengine.googleapis.com,aiplatform.googleapis.com,storage.googleapis.com" \
  --access-levels="" \
  --perimeter-type="regular"
```

**확인 방법:**
```bash
gcloud access-context-manager perimeters describe gemini-perimeter --policy=POLICY_ID
# 상태: ACTIVE, restricted-services에 3개 API 포함
```

> ⚠️ VPC-SC를 설정하면 경계 밖에서의 API 호출이 차단됩니다. Console 접근, CI/CD 등에 영향이 가므로 Access Level 설정도 필요합니다.

### 4.2 CMEK (고객 관리 암호화 키) 설정

```bash
# 1. KMS 키링 생성
gcloud kms keyrings create gemini-keyring \
  --location=global \
  --project=PROJECT_ID

# 2. 암호화 키 생성
gcloud kms keys create gemini-data-key \
  --keyring=gemini-keyring \
  --location=global \
  --purpose=encryption \
  --project=PROJECT_ID

# 3. Discovery Engine 서비스 계정에 키 사용 권한 부여
gcloud kms keys add-iam-policy-binding gemini-data-key \
  --keyring=gemini-keyring \
  --location=global \
  --member="serviceAccount:service-PROJECT_NUMBER@gcp-sa-discoveryengine.iam.gserviceaccount.com" \
  --role="roles/cloudkms.cryptoKeyEncrypterDecrypter" \
  --project=PROJECT_ID
```

> 이후 데이터 스토어 생성 시 CMEK 키를 지정합니다 (Console 또는 API에서 설정).

**확인 방법:**
```bash
gcloud kms keys describe gemini-data-key \
  --keyring=gemini-keyring \
  --location=global \
  --project=PROJECT_ID
# state: ENABLED
```

### 4.3 감사 로그 설정

```bash
# 데이터 액세스 감사 로그 활성화
gcloud projects get-iam-policy PROJECT_ID --format=json > policy.json

# policy.json에 아래 추가:
# {
#   "auditConfigs": [
#     {
#       "service": "discoveryengine.googleapis.com",
#       "auditLogConfigs": [
#         { "logType": "ADMIN_READ" },
#         { "logType": "DATA_READ" },
#         { "logType": "DATA_WRITE" }
#       ]
#     }
#   ]
# }

gcloud projects set-iam-policy PROJECT_ID policy.json
```

**확인 방법:**
```bash
gcloud logging read 'protoPayload.serviceName="discoveryengine.googleapis.com"' \
  --project=PROJECT_ID --limit=5
```

### 4.4 액세스 투명성 (선택)

```bash
# 조직 수준에서 액세스 투명성 활성화
gcloud access-transparency enable --organization=ORG_ID
```

**확인 방법:** Console > IAM & Admin > Access Transparency > "Enabled" 표시

---

## 5. 클라이언트 배포 (Day 7~8)

### 5.1 웹 앱 URL 공유

- Console > Gemini Enterprise > Apps > 해당 앱 > "Web App URL" 복사
- 직원에게 이 URL을 배포 (북마크 또는 인트라넷에 링크)

### 5.2 Chrome Enterprise 사이드바 배포

1. Google Admin Console (admin.google.com) 접속
2. Devices > Chrome > Settings > Users & browsers
3. "Gemini Enterprise" 섹션에서 사이드바 활성화
4. 대상 OU(조직 단위) 선택

> Google Workspace 없는 환경에서는 Chrome Enterprise의 클라우드 관리형 브라우저 정책으로 배포

### 5.3 Slack 앱 배포

1. Console > Gemini Enterprise > Apps > 해당 앱 > "Slack Integration"
2. Slack App ID와 연결 설정
3. Slack 워크스페이스에 앱 설치 → 채널에 초대

**확인 방법:** Slack에서 Gemini 앱 멘션 → 사내 문서 기반 답변이 오면 성공

---

## 6. 인수인계 (핸드오프)

### 6.1 완료 확인 체크리스트

| # | 항목 | 상태 |
|---|------|:---:|
| 1 | GCP 프로젝트 + API 활성화 | ☐ |
| 2 | WIF 설정 (또는 Google Identity 확인) | ☐ |
| 3 | IAM 역할 배정 완료 | ☐ |
| 4 | 데이터 스토어 생성 + 데이터 소스 연결 | ☐ |
| 5 | 초기 색인 완료 확인 | ☐ |
| 6 | 앱 생성 + 데이터 스토어 연결 | ☐ |
| 7 | 검색 테스트 (정확도 확인) | ☐ |
| 8 | VPC-SC 설정 (해당 시) | ☐ |
| 9 | CMEK 설정 (해당 시) | ☐ |
| 10 | 감사 로그 활성화 | ☐ |
| 11 | 클라이언트 배포 (웹/Chrome/Slack) | ☐ |
| 12 | 관리자 교육 완료 | ☐ |

### 6.2 고객에게 전달할 문서

| 문서 | 내용 |
|------|------|
| 아키텍처 구성도 | 프로젝트, IAM, VPC-SC, 데이터 흐름 다이어그램 |
| 관리자 운영 가이드 | 데이터 소스 추가/삭제, 에이전트 관리, 사용자 권한 관리 |
| 검색 품질 튜닝 가이드 | 서빙 컨트롤, 프리앰블, 부스트 조정 방법 |
| 장애 대응 절차 | 에스컬레이션 경로, 로그 확인 방법 |

### 6.3 에스컬레이션 경로

| 단계 | 담당 | 연락처 |
|------|------|--------|
| 1차 | 고객 GCP 관리자 | (고객 제공) |
| 2차 | 파트너 엔지니어 (우리) | (우리 연락처) |
| 3차 | Google Cloud Support | https://cloud.google.com/support-hub/ |

---

## 7. 트러블슈팅 런북

### 7.1 빠른 대응 표

| 증상 | 1차 확인 | 2차 조치 |
|------|----------|----------|
| WIF 로그인 실패 | IdP OIDC 설정(Issuer, Client ID) 대조 | WIF Pool/Provider 상태 확인 (`ACTIVE`인지) |
| 검색 결과 없음 | 데이터 스토어에 앱이 연결됐는지 | 색인 상태 확인 (완료됐는지) |
| 색인이 안 끝남 | Cloud Logging에서 에러 확인 | 데이터 소스 접근 권한 문제 (OAuth 재인증) |
| VPC-SC 에러 403 | 서비스 경계에 API 포함 여부 | Access Level 설정 (Console IP 허용) |
| 커넥터 동기화 실패 | 커넥터 상태 확인 (Console) | Cloud Logging > 커넥터 에러 로그 |
| 느린 검색 응답 | 데이터 스토어 크기/복잡도 확인 | 서빙 컨트롤 최적화, 불필요한 필드 제외 |

### 7.2 로그 확인 명령어

```bash
# Discovery Engine 전체 로그
gcloud logging read 'resource.type="discovery_engine_data_store"' \
  --project=PROJECT_ID --limit=20

# 특정 에러만
gcloud logging read 'resource.type="discovery_engine_data_store" AND severity>=ERROR' \
  --project=PROJECT_ID --limit=10

# 감사 로그
gcloud logging read 'protoPayload.serviceName="discoveryengine.googleapis.com"' \
  --project=PROJECT_ID --limit=10

# WIF 인증 로그
gcloud logging read 'resource.type="audited_resource" AND protoPayload.serviceName="sts.googleapis.com"' \
  --project=PROJECT_ID --limit=10
```

### 7.3 Google Cloud Support 요청 시 준비할 것

- GCP 프로젝트 ID
- 데이터 스토어 / 앱 ID
- 에러 발생 시각 (UTC)
- 관련 로그 (위 명령어로 추출)
- 재현 절차
