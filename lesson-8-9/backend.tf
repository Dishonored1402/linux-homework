# Конфігурація віддаленого бекенду Terraform у S3 та блокувань у DynamoDB
terraform {
  backend "s3" {
    bucket         = "devops-lesson-8-9-tfstate-bucket"
    key            = "lesson-8-9/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "devops-lesson-8-9-tf-locks"
    encrypt        = true
  }
}
