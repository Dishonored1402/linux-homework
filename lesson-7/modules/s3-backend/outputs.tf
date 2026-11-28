output "s3_bucket_name" {
  value = aws_s3_bucket.terraform_state.id
}

output "s3_bucket_url" {
  value = aws_s3_bucket.terraform_state.bucket_domain_name
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.terraform_locks.name
}
