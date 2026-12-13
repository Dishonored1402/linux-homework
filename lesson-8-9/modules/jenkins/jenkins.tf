resource "kubernetes_namespace" "jenkins" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "jenkins" {
  name             = "jenkins"
  repository       = "https://charts.jenkins.io"
  chart            = "jenkins"
  version          = var.chart_version
  namespace        = kubernetes_namespace.jenkins.metadata[0].name
  create_namespace = false
  timeout          = 600

  values = [
    file("${path.module}/values.yaml")
  ]

  set {
    name  = "controller.adminUser"
    value = var.admin_user
  }

  set_sensitive {
    name  = "controller.adminPassword"
    value = var.admin_password
  }

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = var.kaniko_role_arn
  }

  set {
    name  = "controller.JCasC.enabled"
    value = "true"
  }

  set {
    name  = "controller.JCasC.defaultConfig"
    value = "true"
  }

  set {
    name  = "controller.JCasC.configScripts.gitops-and-job"
    value = <<-YAML
      credentials:
        system:
          domainCredentials:
            - credentials:
                - usernamePassword:
                    scope: GLOBAL
                    id: "gitops-creds"
                    username: "${var.gitops_repo_username}"
                    password: "${var.gitops_repo_password}"
                    description: "GitOps repository credentials managed by JCasC"
      jobs:
        - script: >
            pipelineJob('${var.job_name}') {
              definition {
                cpsScm {
                  scm {
                    git {
                      remote {
                        url('${var.gitops_repo_url}')
                        credentialsId('gitops-creds')
                      }
                      branch('*/${var.gitops_repo_branch}')
                    }
                  }
                  scriptPath('lesson-8-9/Jenkinsfile')
                }
              }
            }
    YAML
  }
}
