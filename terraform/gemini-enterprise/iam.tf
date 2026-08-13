# ============================================================
# 5. IAM 역할 바인딩
# 관리자와 사용자에게 적절한 권한 부여
# ============================================================

# 관리자: Gemini Enterprise 전체 관리 권한
resource "google_project_iam_member" "admin" {
  for_each = toset(var.admin_members)

  project = var.project_id
  role    = "roles/discoveryengine.agentspaceAdmin"
  member  = each.value
}

# 사용자: Gemini Enterprise 검색/어시스턴트 사용 권한
resource "google_project_iam_member" "viewer" {
  for_each = toset(var.viewer_members)

  project = var.project_id
  role    = "roles/discoveryengine.agentspaceUser"
  member  = each.value
}
