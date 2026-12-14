terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Включается после создания S3-бакета и DynamoDB-таблицы через модуль s3-backend
  # backend "s3" {
  #   bucket         = "ВАШ_BUCKET_NAME"
  #   key            = "lesson-db-module/terraform.tfstate"
  #   region         = "us-west-2"
  #   dynamodb_table = "ВАШ_LOCK_TABLE_NAME"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}
