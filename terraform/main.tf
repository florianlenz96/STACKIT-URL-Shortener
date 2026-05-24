terraform {
  required_providers {
    stackit = {
      source  = "stackitcloud/stackit"
      version = "~> 0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3"
    }
  }
}

provider "stackit" {
  default_region = var.region
}

provider "kubernetes" {
  host                   = yamldecode(stackit_ske_kubeconfig.main.kube_config).clusters[0].cluster.server
  cluster_ca_certificate = base64decode(yamldecode(stackit_ske_kubeconfig.main.kube_config).clusters[0].cluster["certificate-authority-data"])
  client_certificate     = base64decode(yamldecode(stackit_ske_kubeconfig.main.kube_config).users[0].user["client-certificate-data"])
  client_key             = base64decode(yamldecode(stackit_ske_kubeconfig.main.kube_config).users[0].user["client-key-data"])
}
