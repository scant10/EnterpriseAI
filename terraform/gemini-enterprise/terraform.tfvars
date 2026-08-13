# ============================================================
# Gemini Enterprise 배포 설정 파일
# ============================================================
# 이 파일만 수정하면 전체 배포가 완료됩니다.
# 아래 값들을 실제 환경에 맞게 변경하세요.
# ============================================================

# --- 기본 GCP 프로젝트 설정 ---
project_id         = "my-gemini-project"       # GCP 프로젝트 ID
billing_project_id = "my-gemini-project"       # 결제 프로젝트 ID (보통 같은 값)
region             = "us-central1"             # 리소스 생성 리전
location           = "global"                  # 데이터 스토어 위치 ("global", "us", "eu" 등)

# --- 직원 ID 제휴 (WIF) 설정 ---
# 회사에서 사용하는 IdP(Okta, Azure AD 등) 정보
wif_pool_id        = "gemini-enterprise-pool"  # WIF 풀 ID (영문소문자, 하이픈)
wif_pool_display   = "Gemini Enterprise Users" # WIF 풀 표시 이름
wif_provider_id    = "my-oidc-provider"        # OIDC Provider ID
oidc_issuer_uri    = "https://login.microsoftonline.com/TENANT_ID/v2.0"  # IdP의 Issuer URI
oidc_client_id     = "YOUR_CLIENT_ID"          # IdP에서 발급받은 Client ID

# --- Gemini Enterprise 앱 설정 ---
app_display_name   = "Gemini Enterprise Search" # 앱 표시 이름

# --- 데이터 스토어 설정 ---
data_stores = [
  {
    id           = "company-docs-store"
    display_name = "회사 문서 저장소"
  },
  {
    id           = "knowledge-base-store"
    display_name = "지식 베이스"
  }
]

# --- 데이터 커넥터 설정 (선택) ---
# 서드파티 데이터 소스를 연결하려면 아래를 활성화하세요.
enable_jira_connector = false
jira_config = {
  collection_id   = "jira-collection"
  display_name    = "Jira Cloud"
  instance_uri    = "https://your-company.atlassian.net"
  client_id       = ""
  client_secret   = ""
  entity_name     = "issues"
  refresh_seconds = "7200s"
}

enable_confluence_connector = false
confluence_config = {
  collection_id   = "confluence-collection"
  display_name    = "Confluence"
  instance_uri    = "https://your-company.atlassian.net/wiki"
  client_id       = ""
  client_secret   = ""
  entity_name     = "pages"
  refresh_seconds = "7200s"
}

# --- IAM 설정 ---
# Gemini Enterprise 관리자 이메일 목록
admin_members = [
  "user:admin@your-company.com",
]

# Gemini Enterprise 일반 사용자 (WIF 그룹 기반 권장)
viewer_members = [
  "principalSet://iam.googleapis.com/locations/global/workforcePools/gemini-enterprise-pool/group/all-employees",
]
