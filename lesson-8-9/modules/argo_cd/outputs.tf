# Namespace, у якому розгорнуто Argo CD
output "namespace" {
  value = kubernetes_namespace.argocd.metadata[0].name
}

# Команда для отримання початкового пароля адміністратора Argo CD
output "argocd_admin_password_command" {
  value = "kubectl -n ${var.namespace} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
}
