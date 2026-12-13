variable "aws_region" {
  type    = string
  default = "us-west-2"
}

variable "project_name" {
  type    = string
  default = "lesson-8-9"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "tfstate_bucket_name" {
  type    = string
  default = "devops-lesson-8-9-tfstate-bucket"
}

variable "tfstate_lock_table" {
  type    = string
  default = "devops-lesson-8-9-tf-locks"
}

variable "vpc_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.10.1.0/24", "10.10.2.0/24", "10.10.3.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.10.11.0/24", "10.10.12.0/24", "10.10.13.0/24"]
}

variable "azs" {
  type    = list(string)
  default = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

variable "ecr_repo_name" {
  type    = string
  default = "django-lesson-8-9"
}

variable "eks_cluster_name" {
  type    = string
  default = "eks-lesson-8-9"
}

variable "eks_version" {
  type    = string
  default = "1.30"
}

variable "eks_node_instance_type" {
  type    = string
  default = "t3.medium"
}

variable "eks_node_desired_size" {
  type    = number
  default = 2
}

variable "eks_node_min_size" {
  type    = number
  default = 1
}

variable "eks_node_max_size" {
  type    = number
  default = 3
}

variable "jenkins_namespace" {
  type    = string
  default = "jenkins"
}

variable "jenkins_chart_version" {
  type    = string
  default = "5.4.14"
}

variable "jenkins_admin_user" {
  type    = string
  default = "admin"
}

variable "jenkins_admin_password" {
  type      = string
  sensitive = true
}

variable "argocd_namespace" {
  type    = string
  default = "argocd"
}

variable "argocd_chart_version" {
  type    = string
  default = "7.7.11"
}

variable "gitops_repo_url" {
  type = string
}

variable "gitops_repo_branch" {
  type    = string
  default = "main"
}

variable "gitops_chart_path" {
  type    = string
  default = "charts/django-app"
}

variable "app_name" {
  type    = string
  default = "django-app"
}

variable "app_namespace" {
  type    = string
  default = "django-app"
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
