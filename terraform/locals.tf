locals {
  project     = "project-e685c2ce-f77d-42d0-805"
  region      = "asia-northeast1"
  run_sa      = "653889681179-compute@developer.gserviceaccount.com"
  image       = "asia-northeast1-docker.pkg.dev/project-e685c2ce-f77d-42d0-805/webapp/webapp:${var.image_tag}"
  db_instance = "myapp-db"
  db_name     = "myapp"
  db_user     = "user4myapp"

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
    { name = "QUEUE_CONNECTION", value = "sync" },
    { name = "FILESYSTEM_DISK",  value = "gcs" },
    { name = "GCS_BUCKET",       value = google_storage_bucket.images.name },
  ]
}
