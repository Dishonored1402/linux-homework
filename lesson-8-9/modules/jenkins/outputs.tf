output "namespace" {
  value = kubernetes_namespace.jenkins.metadata[0].name
}

output "admin_password" {
  value     = var.admin_password
  sensitive = true
}
