# ============================================================
# 4. 데이터 커넥터 (선택사항)
# Jira, Confluence 등 서드파티 데이터 소스 연결
# terraform.tfvars에서 enable_xxx_connector = true로 활성화
# ============================================================

# --- Jira Cloud 커넥터 ---
resource "google_discovery_engine_data_connector" "jira" {
  count = var.enable_jira_connector ? 1 : 0

  project                 = var.project_id
  location                = var.location
  collection_id           = var.jira_config.collection_id
  collection_display_name = var.jira_config.display_name

  data_source = "jira"

  json_params = jsonencode({
    "instance_uri"  = var.jira_config.instance_uri
    "client_id"     = var.jira_config.client_id
    "client_secret" = var.jira_config.client_secret
  })

  refresh_interval = var.jira_config.refresh_seconds
  connector_modes  = ["FEDERATED"]

  entities {
    entity_name = var.jira_config.entity_name
  }

  depends_on = [google_project_service.apis]
}

# --- Confluence 커넥터 ---
resource "google_discovery_engine_data_connector" "confluence" {
  count = var.enable_confluence_connector ? 1 : 0

  project                 = var.project_id
  location                = var.location
  collection_id           = var.confluence_config.collection_id
  collection_display_name = var.confluence_config.display_name

  data_source = "confluence"

  json_params = jsonencode({
    "instance_uri"  = var.confluence_config.instance_uri
    "client_id"     = var.confluence_config.client_id
    "client_secret" = var.confluence_config.client_secret
  })

  refresh_interval = var.confluence_config.refresh_seconds
  connector_modes  = ["FEDERATED"]

  entities {
    entity_name = var.confluence_config.entity_name
  }

  depends_on = [google_project_service.apis]
}
