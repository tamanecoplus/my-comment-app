provider "google" {
  project = local.project
  region  = local.region
}

locals {
  project        = "project-e685c2ce-f77d-42d0-805"
  region         = "asia-northeast1"
  run_sa         = "653889681179-compute@developer.gserviceaccount.com"
  image          = "asia-northeast1-docker.pkg.dev/project-e685c2ce-f77d-42d0-805/webapp/webapp:${var.image_tag}"
  db_instance    = "myapp-db"
  db_name        = "myapp"
  db_user        = "user4myapp"

  # Cloud Run / Job 共通の環境変数
  app_env = [
    { name = "APP_ENV",          value = "production" },
    { name = "APP_DEBUG",        value = "false" },
    { name = "LOG_CHANNEL",      value = "stderr" },
    { name = "DB_CONNECTION",    value = "mysql" },
    { name = "DB_HOST",          value = google_sql_database_instance.myapp.private_ip_address },
    { name = "DB_PORT",          value = "3306" },
    { name = "DB_DATABASE",      value = local.db_name },
    { name = "DB_USERNAME",      value = local.db_user },
    { name = "SESSION_DRIVER",   value = "redis" },
    { name = "CACHE_STORE",      value = "redis" },
    { name = "REDIS_CLIENT",     value = "predis" },
    { name = "REDIS_HOST",       value = google_redis_instance.cache.host },
    { name = "REDIS_PORT",       value = "6379" },
    { name = "QUEUE_CONNECTION",  value = "sync" },
    { name = "FILESYSTEM_DISK",   value = "gcs" },
    { name = "GCS_BUCKET",        value = google_storage_bucket.images.name },
  ]
}

# -----------------------------------------------------------------------
# Memorystore (Redis)
# -----------------------------------------------------------------------
resource "google_redis_instance" "cache" {
  name           = "myapp-redis"
  tier           = "BASIC"
  memory_size_gb = 1
  region         = local.region
  redis_version  = "REDIS_7_2"
  display_name   = "myapp Redis"
}

# -----------------------------------------------------------------------
# Artifact Registry
# -----------------------------------------------------------------------
resource "google_artifact_registry_repository" "webapp" {
  location      = local.region
  repository_id = "webapp"
  format        = "DOCKER"
  description   = "Laravel webapp images"
}

# -----------------------------------------------------------------------
# VPC Peering for Cloud SQL private IP
# -----------------------------------------------------------------------
resource "google_compute_global_address" "private_ip_range" {
  name          = "private-ip-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = "projects/${local.project}/global/networks/default"
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = "projects/${local.project}/global/networks/default"
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_range.name]
}

# -----------------------------------------------------------------------
# Cloud SQL
# -----------------------------------------------------------------------
resource "google_sql_database_instance" "myapp" {
  name             = local.db_instance
  database_version = "MYSQL_8_4"
  region           = local.region

  depends_on = [google_service_networking_connection.private_vpc_connection]

  settings {
    tier = "db-f1-micro"

    backup_configuration {
      enabled = false
    }

    database_flags {
      name  = "cloudsql_iam_authentication"
      value = "on"
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = "projects/${local.project}/global/networks/default"
    }
  }

  deletion_protection = true

  lifecycle {
    ignore_changes = [settings[0].enable_dataplex_integration]
  }
}

resource "google_sql_database" "myapp" {
  name     = local.db_name
  instance = google_sql_database_instance.myapp.name
}

resource "google_sql_user" "app" {
  name     = local.db_user
  instance = google_sql_database_instance.myapp.name
  password = data.google_secret_manager_secret_version.db_password.secret_data

  lifecycle {
    # パスワードは Secret Manager で管理するため Terraform での変更を無視
    ignore_changes = [password]
  }
}

# -----------------------------------------------------------------------
# Secret Manager
# -----------------------------------------------------------------------
resource "google_secret_manager_secret" "app_key" {
  secret_id = "APP_KEY"
  replication {
    auto {}
  }
}

resource "google_secret_manager_secret" "db_password" {
  secret_id = "DB_PASSWORD"
  replication {
    auto {}
  }
}

data "google_secret_manager_secret_version" "db_password" {
  secret = google_secret_manager_secret.db_password.secret_id
}

# -----------------------------------------------------------------------
# IAM — 実行サービスアカウント（Compute Engine default SA）に付与
# -----------------------------------------------------------------------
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

# -----------------------------------------------------------------------
# Cloud Run Service
# -----------------------------------------------------------------------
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

resource "google_cloud_run_v2_service_iam_member" "webapp_noauth" {
  location = google_cloud_run_v2_service.webapp.location
  name     = google_cloud_run_v2_service.webapp.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# -----------------------------------------------------------------------
# Cloud Run Job — マイグレーション
# -----------------------------------------------------------------------
resource "google_cloud_run_v2_job" "migrate" {
  lifecycle {
    ignore_changes = [client, client_version]
  }
  name     = "webapp-migrate"
  location = local.region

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

# -----------------------------------------------------------------------
# Cloud Storage — 画像保存バケット（US リージョン＝常時無料枠）
# -----------------------------------------------------------------------
resource "google_storage_bucket" "images" {
  name                        = "${local.project}-images"
  location                    = "US"
  force_destroy               = false
  public_access_prevention    = "inherited"
  uniform_bucket_level_access = true
}

resource "google_storage_bucket_iam_member" "images_public_read" {
  bucket = google_storage_bucket.images.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# -----------------------------------------------------------------------
# Outputs
# -----------------------------------------------------------------------
output "redis_host" {
  value       = google_redis_instance.cache.host
  description = "Memorystore Redis のホスト IP"
}

output "service_url" {
  value       = google_cloud_run_v2_service.webapp.uri
  description = "Cloud Run サービス URL"
}

output "migrate_job_name" {
  value       = google_cloud_run_v2_job.migrate.name
  description = "マイグレーション実行コマンド: gcloud run jobs execute webapp-migrate --region=asia-northeast1 --wait"
}
