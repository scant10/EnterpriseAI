# ============================================================
# 배포 결과 출력
# terraform apply 후 아래 값들이 표시됩니다.
# ============================================================

output "project_id" {
  description = "배포된 GCP 프로젝트 ID"
  value       = var.project_id
}

output "wif_pool_name" {
  description = "직원 ID 제휴 풀 리소스 이름"
  value       = google_iam_workforce_pool.gemini_pool.name
}

output "wif_provider_name" {
  description = "OIDC Provider 리소스 이름"
  value       = google_iam_workforce_pool_provider.oidc_provider.name
}

output "data_store_ids" {
  description = "생성된 데이터 스토어 ID 목록"
  value       = [for ds in google_discovery_engine_data_store.stores : ds.data_store_id]
}

output "enabled_apis" {
  description = "활성화된 API 목록"
  value       = [for api in google_project_service.apis : api.service]
}
