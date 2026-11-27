terraform {
  backend "s3" {
    bucket         = "dishonored1402-lesson-5-tfstate"
    key            = "lesson-5/terraform.tfstate"
    region         = "us-west-2"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
