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

variable "gitops_repo_url" {
  type = string
}

variable "gitops_repo_branch" {
  type = string
}

variable "gitops_chart_path" {
  type = string
}

variable "gitops_repo_username" {
  type    = string
  default = "git"
}

variable "gitops_repo_password" {
  type      = string
  sensitive = true
  default   = ""
}

variable "app_name" {
  type = string
}

variable "app_namespace" {
  type = string
}
