# 実行サービスアカウント（Compute Engine default SA）へのプロジェクトレベル IAM
resource "google_project_iam_member" "run_cloudsql_client" {
  project = local.project
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${local.run_sa}"
}

resource "google_project_iam_member" "run_secret_accessor" {
  project = local.project
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${local.run_sa}"
}

resource "google_project_iam_member" "run_storage_admin" {
  project = local.project
  role    = "roles/storage.admin"
  member  = "serviceAccount:${local.run_sa}"
}

resource "google_project_iam_member" "run_builds_builder" {
  project = local.project
  role    = "roles/cloudbuild.builds.builder"
  member  = "serviceAccount:${local.run_sa}"
}

# Cloud Run Service — 未認証アクセスを許可
resource "google_cloud_run_v2_service_iam_member" "webapp_noauth" {
  location = google_cloud_run_v2_service.webapp.location
  name     = google_cloud_run_v2_service.webapp.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Cloud Storage — 画像バケットへのパブリック読み取りを許可
resource "google_storage_bucket_iam_member" "images_public_read" {
  bucket = google_storage_bucket.images.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}
