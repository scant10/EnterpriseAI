# ============================================================
# 2. 직원 ID 제휴 (Workforce Identity Federation)
# 외부 IdP(Okta, Azure AD 등)로 로그인할 수 있게 설정
# ============================================================

resource "google_iam_workforce_pool" "gemini_pool" {
  workforce_pool_id = var.wif_pool_id
  parent            = "organizations/${data.google_organization.org.org_id}"
  location          = "global"
  display_name      = var.wif_pool_display
  description       = "Gemini Enterprise 사용자를 위한 직원 ID 풀"

  depends_on = [google_project_service.apis]
}

resource "google_iam_workforce_pool_provider" "oidc_provider" {
  workforce_pool_id = google_iam_workforce_pool.gemini_pool.workforce_pool_id
  location          = "global"
  provider_id       = var.wif_provider_id
  display_name      = "OIDC Provider"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "google.display_name"  = "assertion.name"
    "google.groups"        = "assertion.groups"
  }

  oidc {
    issuer_uri = var.oidc_issuer_uri
    client_id  = var.oidc_client_id

    web_sso_config {
      response_type             = "CODE"
      assertion_claims_behavior = "MERGE_USER_INFO_OVER_ID_TOKEN_CLAIMS"
    }
  }
}

# 조직 정보 조회
data "google_organization" "org" {
  domain = split("@", var.admin_members[0])[1]
}
