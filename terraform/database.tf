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
