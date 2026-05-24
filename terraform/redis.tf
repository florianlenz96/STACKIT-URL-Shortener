resource "stackit_redis_instance" "main" {
  project_id = var.project_id
  name       = "${var.app_name}-redis"
  version    = var.redis_version
  plan_name  = "stackit-redis-1.4.10-single"

  parameters = {
    sgw_acl           = "0.0.0.0/0" # demo: restrict to SKE network CIDR in production
    enable_monitoring = false
  }
}

resource "stackit_redis_credential" "main" {
  project_id  = var.project_id
  instance_id = stackit_redis_instance.main.instance_id
}
