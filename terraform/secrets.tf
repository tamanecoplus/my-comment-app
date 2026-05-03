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
