output "namespace" {
  value = kubernetes_namespace.argocd.metadata[0].name
}

output "initial_admin_password" {
  value     = try(data.kubernetes_secret.argocd_initial_admin_secret.data["password"], "")
  sensitive = true
}

data "kubernetes_secret" "argocd_initial_admin_secret" {
  metadata {
    name      = "argocd-initial-admin-secret"
    namespace = helm_release.argocd.namespace
  }
  depends_on = [helm_release.argocd]
}
