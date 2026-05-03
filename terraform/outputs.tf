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
