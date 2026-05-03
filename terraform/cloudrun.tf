resource "google_cloud_run_v2_service" "webapp" {
  name     = "webapp"
  location = local.region

  lifecycle {
    ignore_changes = [client, client_version]
  }

  template {
    service_account = local.run_sa

    scaling {
      min_instance_count = 0
      max_instance_count = 3
    }

    vpc_access {
      network_interfaces {
        network    = "default"
        subnetwork = "default"
      }
      egress = "PRIVATE_RANGES_ONLY"
    }

    containers {
      image = local.image

      ports {
        container_port = 8080
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
        cpu_idle          = true
        startup_cpu_boost = true
      }

      dynamic "env" {
        for_each = local.app_env
        content {
          name  = env.value.name
          value = env.value.value
        }
      }

      env {
        name = "APP_KEY"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.app_key.secret_id
            version = "latest"
          }
        }
      }

      env {
        name = "DB_PASSWORD"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.db_password.secret_id
            version = "latest"
          }
        }
      }
    }
  }

  depends_on = [
    google_project_iam_member.run_secret_accessor,
    google_project_iam_member.run_cloudsql_client,
  ]
}

resource "google_cloud_run_v2_job" "migrate" {
  name     = "webapp-migrate"
  location = local.region

  lifecycle {
    ignore_changes = [client, client_version]
  }

  template {
    template {
      service_account = local.run_sa

      max_retries = 1

      vpc_access {
        network_interfaces {
          network    = "default"
          subnetwork = "default"
        }
        egress = "PRIVATE_RANGES_ONLY"
      }

      containers {
        image   = local.image
        command = ["php"]
        args    = ["artisan", "migrate", "--force"]

        dynamic "env" {
          for_each = local.app_env
          content {
            name  = env.value.name
            value = env.value.value
          }
        }

        env {
          name = "APP_KEY"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.app_key.secret_id
              version = "latest"
            }
          }
        }

        env {
          name = "DB_PASSWORD"
          value_source {
            secret_key_ref {
              secret  = google_secret_manager_secret.db_password.secret_id
              version = "latest"
            }
          }
        }
      }
    }
  }
}
