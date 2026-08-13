# Gemini Enterprise Terraform 배포

## 폴더 구조

```
terraform/gemini-enterprise/
├── terraform.tfvars   ← 👉 이 파일만 수정하세요! (모든 설정값)
├── variables.tf       ← 변수 정의 (수정 불필요)
├── main.tf            ← 프로바이더 + API 활성화
├── wif.tf             ← 직원 ID 제휴 (외부 IdP 연결)
├── data_stores.tf     ← 데이터 스토어 생성
├── connectors.tf      ← 서드파티 커넥터 (Jira, Confluence)
├── iam.tf             ← 관리자/사용자 권한 부여
├── outputs.tf         ← 배포 결과 출력
└── README.md          ← 이 파일
```

## 사전 준비

1. [Terraform 설치](https://developer.hashicorp.com/terraform/install) (v1.5.0 이상)
2. [gcloud CLI 설치](https://cloud.google.com/sdk/docs/install) 및 로그인 (아래 참고)
3. GCP 프로젝트 생성 및 결제 활성화
4. 외부 IdP(Okta, Azure AD 등)에서 OIDC 앱 등록 후 Client ID / Issuer URI 확보

---

## GCP CLI 로그인 방법

Terraform이 GCP 리소스를 생성하려면 먼저 로컬에서 GCP 인증을 완료해야 합니다.

### 1단계: gcloud CLI 설치

```bash
# macOS (Homebrew)
brew install google-cloud-sdk

# Linux
curl -O https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz
tar -xf google-cloud-cli-linux-x86_64.tar.gz
./google-cloud-sdk/install.sh

# Windows
# https://cloud.google.com/sdk/docs/install-sdk#windows 에서 설치 프로그램 다운로드
```

설치 확인:
```bash
gcloud version
```

### 2단계: 로그인 (사용자 계정)

```bash
# 브라우저가 열리고 Google 계정으로 로그인합니다
gcloud auth login
```

> 💡 이 명령을 실행하면 브라우저가 뜨고, GCP에 접근 권한이 있는 Google 계정으로 로그인하면 됩니다.

### 3단계: Terraform용 Application Default Credentials 설정

```bash
# Terraform이 사용할 인증 정보를 로컬에 저장합니다
gcloud auth application-default login
```

> 💡 `gcloud auth login`은 gcloud CLI용이고, `application-default login`은 Terraform 같은 외부 도구용입니다. **둘 다** 해야 합니다.

### 4단계: 프로젝트 설정

```bash
# 기본 프로젝트 설정
gcloud config set project YOUR_PROJECT_ID

# 확인
gcloud config get-value project
```

### 5단계: 확인

```bash
# 로그인된 계정 확인
gcloud auth list

# 프로젝트 접근 가능 여부 확인
gcloud projects describe YOUR_PROJECT_ID
```

### (선택) 서비스 계정으로 로그인

CI/CD 파이프라인이나 자동화 환경에서는 서비스 계정 키를 사용합니다:

```bash
# 서비스 계정 키 파일로 인증
gcloud auth activate-service-account \
  --key-file=/path/to/service-account-key.json

# Terraform용 환경변수 설정
export GOOGLE_APPLICATION_CREDENTIALS="/path/to/service-account-key.json"
```

### 전체 흐름 요약

```bash
# 1. 설치 확인
gcloud version

# 2. 로그인
gcloud auth login
gcloud auth application-default login

# 3. 프로젝트 설정
gcloud config set project my-gemini-project

# 4. Terraform 실행
cd terraform/gemini-enterprise
terraform init
terraform plan
terraform apply
```

---

## 배포 방법

```bash
# 1. 설정 파일 수정
vi terraform.tfvars

# 2. 초기화
terraform init

# 3. 변경사항 미리보기
terraform plan

# 4. 배포 실행
terraform apply
```

## 설정 항목 설명

| 항목 | 설명 | 예시 |
|------|------|------|
| `project_id` | GCP 프로젝트 ID | `my-company-gemini` |
| `location` | 데이터 스토어 위치 | `global`, `us`, `eu` |
| `oidc_issuer_uri` | IdP의 Issuer URI | `https://login.microsoftonline.com/TENANT/v2.0` |
| `oidc_client_id` | IdP에서 발급한 Client ID | `abc123-def456...` |
| `data_stores` | 생성할 데이터 스토어 목록 | 배열 형태 |
| `enable_jira_connector` | Jira 연결 여부 | `true` / `false` |
| `admin_members` | 관리자 이메일 | `["user:admin@company.com"]` |

## 커넥터 추가하기

`terraform.tfvars`에서 해당 커넥터를 활성화하고 인증 정보를 입력하세요:

```hcl
enable_jira_connector = true
jira_config = {
  collection_id   = "jira-collection"
  display_name    = "Jira Cloud"
  instance_uri    = "https://mycompany.atlassian.net"
  client_id       = "실제_CLIENT_ID"
  client_secret   = "실제_CLIENT_SECRET"
  entity_name     = "issues"
  refresh_seconds = "7200s"
}
```

## 삭제하기

```bash
terraform destroy
```

## 참고 문서

- [Terraform 데이터 스토어 생성](https://docs.cloud.google.com/gemini/enterprise/docs/connectors/connect-terraform)
- [google_discovery_engine_data_store](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/discovery_engine_data_store)
- [google_discovery_engine_data_connector](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/discovery_engine_data_connector)
- [직원 ID 제휴](https://cloud.google.com/iam/docs/workforce-identity-federation)
