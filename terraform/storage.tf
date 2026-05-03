resource "google_artifact_registry_repository" "webapp" {
  location      = local.region
  repository_id = "webapp"
  format        = "DOCKER"
  description   = "Laravel webapp images"
}

# 画像保存バケット（US リージョン＝常時無料枠）
resource "google_storage_bucket" "images" {
  name                        = "${local.project}-images"
  location                    = "US"
  force_destroy               = false
  public_access_prevention    = "inherited"
  uniform_bucket_level_access = true
}
