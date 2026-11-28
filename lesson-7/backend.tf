# Розкоментуйте після першого створення S3-бакета та DynamoDB через module.s3_backend
# terraform {
#   backend "s3" {
#     bucket         = "dishonored1402-lesson-7-tfstate"
#     key            = "lesson-7/terraform.tfstate"
#     region         = "us-west-2"
#     dynamodb_table = "terraform-locks"
#     encrypt        = true
#   }
# }
