resource "stackit_postgresflex_instance" "main" {
  project_id      = var.project_id
  name            = "${var.app_name}-db"
  acl             = ["0.0.0.0/0"] # demo: restrict to SKE network CIDR in production
  backup_schedule = "00 02 * * *"

  flavor = {
    cpu = 2
    ram = 4
  }

  replicas = 1
  storage = {
    class = "premium-perf2-stackit"
    size  = 5
  }

  version = var.postgres_version
}

resource "stackit_postgresflex_user" "app" {
  project_id  = var.project_id
  instance_id = stackit_postgresflex_instance.main.instance_id
  username    = "urlshortener"
  roles       = ["login"]
}

resource "stackit_postgresflex_database" "app" {
  project_id  = var.project_id
  instance_id = stackit_postgresflex_instance.main.instance_id
  name        = var.postgres_db_name
  owner       = stackit_postgresflex_user.app.username
}
