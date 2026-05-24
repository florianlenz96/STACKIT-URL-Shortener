variable "project_id" {
  description = "STACKIT project ID"
  type        = string
}

variable "app_name" {
  description = "STACKIT application name"
  type        = string
  validation {
    condition     = length(var.app_name) > 0 && length(var.app_name) <= 8
    error_message = "app_name must be between 1 and 8 characters"
  }
}

variable "region" {
  description = "STACKIT region"
  type        = string
  default     = "eu01"
}

variable "registry_url" {
  description = "STACKIT Container Registry base URL"
  type        = string
  default     = "registry.onstackit.cloud"
}

variable "registry_project_id" {
  description = "Project ID used in the Container Registry image path. May differ from project_id if the registry was created in a different project."
  type        = string
  default     = ""
}

variable "backend_image_name" {
  description = "Image name for the backend (without registry prefix)"
  type        = string
  default     = "url-shortener-backend"
}

variable "frontend_image_name" {
  description = "Image name for the frontend (without registry prefix)"
  type        = string
  default     = "url-shortener-frontend"
}

variable "image_tag" {
  description = "Docker image tag"
  type        = string
  default     = "latest"
}

variable "ske_kubernetes_version_min" {
  description = "Minimum Kubernetes version for SKE cluster"
  type        = string
  default     = "1.33"
}

variable "ske_machine_type" {
  description = "SKE node pool machine type"
  type        = string
  default     = "g1a.2d"
}

variable "ske_node_min" {
  description = "Minimum number of SKE nodes"
  type        = number
  default     = 1
}

variable "ske_node_max" {
  description = "Maximum number of SKE nodes"
  type        = number
  default     = 2
}

variable "postgres_version" {
  description = "PostgreSQL Flex version"
  type        = number
  default     = 16
}

variable "postgres_db_name" {
  description = "Name of the application database"
  type        = string
  default     = "urlshortener"
}

variable "redis_version" {
  description = "Redis version"
  type        = string
  default     = "7"
}

variable "registry_username" {
  description = "STACKIT Container Registry username (your STACKIT email)"
  type        = string
}

variable "registry_password" {
  description = "STACKIT Container Registry password (CLI secret from your profile)"
  type        = string
  sensitive   = true
}

variable "app_replicas" {
  description = "Number of replicas for backend and frontend Deployments"
  type        = number
  default     = 2
}
