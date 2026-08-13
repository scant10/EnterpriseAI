# ============================================================
# Gemini Enterprise Terraform 배포
# 참고: https://docs.cloud.google.com/gemini/enterprise/docs/connectors/connect-terraform
# ============================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 7.7.0"
    }
  }
}

provider "google" {
  project               = var.project_id
  region                = var.region
  user_project_override = true
  billing_project       = var.billing_project_id
}

# ============================================================
# 1. 필수 API 활성화
# ============================================================

resource "google_project_service" "apis" {
  for_each = toset([
    "discoveryengine.googleapis.com",
    "aiplatform.googleapis.com",
    "storage.googleapis.com",
    "iam.googleapis.com",
  ])

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}
