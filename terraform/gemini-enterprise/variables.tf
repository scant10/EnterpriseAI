# ============================================================
# 변수 정의
# 실제 값은 terraform.tfvars 에서 설정합니다.
# ============================================================

variable "project_id" {
  description = "GCP 프로젝트 ID"
  type        = string
}

variable "billing_project_id" {
  description = "결제 프로젝트 ID"
  type        = string
}

variable "region" {
  description = "기본 리전 (예: us-central1)"
  type        = string
  default     = "us-central1"
}

variable "location" {
  description = "데이터 스토어 위치 (global, us, eu 등)"
  type        = string
  default     = "global"
}

# --- WIF 변수 ---
variable "wif_pool_id" {
  description = "직원 ID 제휴 풀 ID"
  type        = string
}

variable "wif_pool_display" {
  description = "직원 ID 제휴 풀 표시 이름"
  type        = string
}

variable "wif_provider_id" {
  description = "OIDC Provider ID"
  type        = string
}

variable "oidc_issuer_uri" {
  description = "IdP Issuer URI (예: https://login.microsoftonline.com/TENANT/v2.0)"
  type        = string
}

variable "oidc_client_id" {
  description = "IdP Client ID"
  type        = string
}

# --- 앱 변수 ---
variable "app_display_name" {
  description = "Gemini Enterprise 앱 표시 이름"
  type        = string
  default     = "Gemini Enterprise Search"
}

# --- 데이터 스토어 변수 ---
variable "data_stores" {
  description = "생성할 데이터 스토어 목록"
  type = list(object({
    id           = string
    display_name = string
  }))
  default = []
}

# --- 커넥터 변수 ---
variable "enable_jira_connector" {
  description = "Jira 커넥터 활성화 여부"
  type        = bool
  default     = false
}

variable "jira_config" {
  description = "Jira 커넥터 설정"
  type = object({
    collection_id   = string
    display_name    = string
    instance_uri    = string
    client_id       = string
    client_secret   = string
    entity_name     = string
    refresh_seconds = string
  })
  default = {
    collection_id   = ""
    display_name    = ""
    instance_uri    = ""
    client_id       = ""
    client_secret   = ""
    entity_name     = "issues"
    refresh_seconds = "7200s"
  }
}

variable "enable_confluence_connector" {
  description = "Confluence 커넥터 활성화 여부"
  type        = bool
  default     = false
}

variable "confluence_config" {
  description = "Confluence 커넥터 설정"
  type = object({
    collection_id   = string
    display_name    = string
    instance_uri    = string
    client_id       = string
    client_secret   = string
    entity_name     = string
    refresh_seconds = string
  })
  default = {
    collection_id   = ""
    display_name    = ""
    instance_uri    = ""
    client_id       = ""
    client_secret   = ""
    entity_name     = "pages"
    refresh_seconds = "7200s"
  }
}

# --- IAM 변수 ---
variable "admin_members" {
  description = "Gemini Enterprise 관리자 목록 (예: user:admin@company.com)"
  type        = list(string)
  default     = []
}

variable "viewer_members" {
  description = "Gemini Enterprise 사용자 목록 (WIF principalSet 권장)"
  type        = list(string)
  default     = []
}
