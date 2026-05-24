output "ske_cluster_name" {
  description = "Name of the SKE cluster"
  value       = stackit_ske_cluster.main.name
}

output "postgres_host" {
  description = "PostgreSQL Flex connection host (from user resource)"
  value       = stackit_postgresflex_user.app.host
}

output "redis_host" {
  description = "Redis instance host (from credential)"
  value       = stackit_redis_credential.main.host
  sensitive   = true
}

output "backend_image" {
  description = "Full backend image URI pushed to SCR"
  value       = "${var.registry_url}/${var.project_id}/${var.backend_image_name}:${var.image_tag}"
}

output "frontend_image" {
  description = "Full frontend image URI pushed to SCR"
  value       = "${var.registry_url}/${var.project_id}/${var.frontend_image_name}:${var.image_tag}"
}

output "frontend_service_note" {
  description = "How to get the frontend LoadBalancer IP once it's assigned"
  value       = "Run: kubectl get svc frontend -n url-shortener -o jsonpath='{.status.loadBalancer.ingress[0].ip}'"
}
