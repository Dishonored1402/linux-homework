resource "kubernetes_namespace" "argocd" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.chart_version
  namespace        = kubernetes_namespace.argocd.metadata[0].name
  create_namespace = false
  timeout          = 600

  values = [
    file("${path.module}/values.yaml")
  ]
}

resource "helm_release" "argocd_apps" {
  name       = "argocd-apps"
  chart      = "${path.module}/charts"
  namespace  = kubernetes_namespace.argocd.metadata[0].name
  depends_on = [helm_release.argocd]

  set {
    name  = "repo.url"
    value = var.gitops_repo_url
  }

  set {
    name  = "repo.targetRevision"
    value = var.gitops_repo_branch
  }

  set {
    name  = "repo.username"
    value = var.gitops_repo_username
  }

  set_sensitive {
    name  = "repo.password"
    value = var.gitops_repo_password
  }

  set {
    name  = "application.name"
    value = var.app_name
  }

  set {
    name  = "application.path"
    value = var.gitops_chart_path
  }

  set {
    name  = "application.destinationNamespace"
    value = var.app_namespace
  }
}
