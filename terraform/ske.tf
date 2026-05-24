resource "stackit_ske_cluster" "main" {
  project_id             = var.project_id
  name                   = "${var.app_name}ske"
  kubernetes_version_min = var.ske_kubernetes_version_min

  node_pools = [
    {
      name         = "default"
      machine_type = var.ske_machine_type
      os_name      = "flatcar"
      minimum      = tostring(var.ske_node_min)
      maximum      = tostring(var.ske_node_max)

      availability_zones = ["${var.region}-1"]
      volume_type        = "storage_premium_perf1"
      volume_size        = "20"
    }
  ]

  maintenance = {
    enable_kubernetes_version_updates    = true
    enable_machine_image_version_updates = true
    start                                = "01:00:00Z"
    end                                  = "02:00:00Z"
  }

  network = {
    control_plane = {
      access_scope = "PUBLIC"
    }
  }
}

resource "stackit_ske_kubeconfig" "main" {
  project_id   = var.project_id
  cluster_name = stackit_ske_cluster.main.name

  refresh        = true
  expiration     = 86400  # 24 hours
  refresh_before = 3600   # refresh 1 hour before expiry
}
