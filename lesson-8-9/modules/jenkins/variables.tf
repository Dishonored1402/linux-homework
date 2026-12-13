variable "cluster_endpoint" {
  type = string
}

variable "cluster_ca_certificate" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "namespace" {
  type = string
}

variable "chart_version" {
  type = string
}

variable "admin_user" {
  type = string
}

variable "admin_password" {
  type      = string
  sensitive = true
}

variable "ecr_registry_url" {
  type = string
}

variable "kaniko_role_arn" {
  type = string
}

variable "gitops_repo_url" {
  type = string
}

variable "gitops_repo_branch" {
  type    = string
  default = "lesson-8-9"
}

variable "gitops_repo_username" {
  type = string
}

variable "gitops_repo_password" {
  type      = string
  sensitive = true
}

variable "job_name" {
  type    = string
  default = "django-ci-cd"
}
