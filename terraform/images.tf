locals {
  reg_project    = var.registry_project_id != "" ? var.registry_project_id : var.project_id
  backend_image  = "${var.registry_url}/${local.reg_project}/${var.backend_image_name}:${var.image_tag}"
  frontend_image = "${var.registry_url}/${local.reg_project}/${var.frontend_image_name}:${var.image_tag}"

  backend_src_hash = sha256(join("", [
    filemd5("${path.module}/../backend/Dockerfile"),
    filemd5("${path.module}/../backend/package.json"),
    filemd5("${path.module}/../backend/src/index.js"),
    filemd5("${path.module}/../backend/src/db.js"),
    filemd5("${path.module}/../backend/src/cache.js"),
  ]))

  frontend_src_hash = sha256(join("", [
    filemd5("${path.module}/../frontend/Dockerfile"),
    filemd5("${path.module}/../frontend/index.html"),
    filemd5("${path.module}/../frontend/nginx.conf"),
  ]))
}

resource "null_resource" "push_backend" {
  triggers = {
    src_hash = local.backend_src_hash
    image    = local.backend_image
  }

  provisioner "local-exec" {
    command = <<-EOT
      docker build --platform linux/amd64 -t ${local.backend_image} ${path.module}/../backend
      docker push ${local.backend_image}
    EOT
  }
}

resource "null_resource" "push_frontend" {
  triggers = {
    src_hash = local.frontend_src_hash
    image    = local.frontend_image
  }

  provisioner "local-exec" {
    command = <<-EOT
      docker build --platform linux/amd64 -t ${local.frontend_image} ${path.module}/../frontend
      docker push ${local.frontend_image}
    EOT
  }
}
