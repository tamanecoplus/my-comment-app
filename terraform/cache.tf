resource "google_redis_instance" "cache" {
  name           = "myapp-redis"
  tier           = "BASIC"
  memory_size_gb = 1
  region         = local.region
  redis_version  = "REDIS_7_2"
  display_name   = "myapp Redis"
}
