provider "google" {
  project = "project-e685c2ce-f77d-42d0-805"
  region  = "asia-northeast1"
}

resource "google_cloud_run_v2_service" "default" {
  name     = "my-hello-service"
  location = "asia-northeast1"
  client   = "terraform"

  template {
    containers {
      image = "gcr.io/cloudrun/hello"
    }
  }
}

resource "google_cloud_run_v2_service_iam_member" "noauth" {
  location = google_cloud_run_v2_service.default.location
  name     = google_cloud_run_v2_service.default.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# サービスURLを出力
output "service_url" {
  value = google_cloud_run_v2_service.default.uri
}
