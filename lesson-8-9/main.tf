terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = var.tfstate_bucket_name
  table_name  = var.tfstate_lock_table
  environment = var.environment
}

module "vpc" {
  source               = "./modules/vpc"
  project_name         = var.project_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  azs                  = var.azs
}

module "ecr" {
  source          = "./modules/ecr"
  repository_name = var.ecr_repo_name
}

module "eks" {
  source             = "./modules/eks"
  cluster_name       = var.eks_cluster_name
  kubernetes_version = var.eks_version
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  node_instance_type = var.eks_node_instance_type
  node_desired_size  = var.eks_node_desired_size
  node_min_size      = var.eks_node_min_size
  node_max_size      = var.eks_node_max_size
}

module "jenkins" {
  source = "./modules/jenkins"

  cluster_endpoint       = module.eks.cluster_endpoint
  cluster_ca_certificate = module.eks.cluster_ca_certificate
  cluster_name           = module.eks.cluster_name
  aws_region             = var.aws_region

  namespace        = var.jenkins_namespace
  chart_version    = var.jenkins_chart_version
  admin_user       = var.jenkins_admin_user
  admin_password   = var.jenkins_admin_password
  ecr_registry_url = module.ecr.repository_url

  depends_on = [module.eks, module.eks.ebs_csi_driver]
}

module "argo_cd" {
  source = "./modules/argo_cd"

  cluster_endpoint       = module.eks.cluster_endpoint
  cluster_ca_certificate = module.eks.cluster_ca_certificate
  cluster_name           = module.eks.cluster_name
  aws_region             = var.aws_region

  namespace     = var.argocd_namespace
  chart_version = var.argocd_chart_version

  gitops_repo_url    = var.gitops_repo_url
  gitops_repo_branch = var.gitops_repo_branch
  gitops_chart_path  = var.gitops_chart_path
  app_name           = var.app_name
  app_namespace      = var.app_namespace

  depends_on = [module.eks, module.eks.ebs_csi_driver]
}
