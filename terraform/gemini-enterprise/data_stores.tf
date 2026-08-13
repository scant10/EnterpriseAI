# ============================================================
# 3. 데이터 스토어 생성
# Gemini Enterprise가 검색할 데이터를 저장하는 공간
# ============================================================

resource "google_discovery_engine_data_store" "stores" {
  for_each = { for ds in var.data_stores : ds.id => ds }

  location                    = var.location
  data_store_id               = each.value.id
  display_name                = each.value.display_name
  industry_vertical           = "GENERIC"
  content_config              = "NO_CONTENT"
  solution_types              = ["SOLUTION_TYPE_SEARCH"]
  create_advanced_site_search = false

  depends_on = [google_project_service.apis]
}
