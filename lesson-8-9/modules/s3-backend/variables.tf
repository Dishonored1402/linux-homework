variable "bucket_name" {
  type        = string
  description = "Имя S3 бакета для Terraform state"
}

variable "table_name" {
  type        = string
  description = "Имя таблицы DynamoDB для блокировки state"
}

variable "environment" {
  type        = string
  description = "Окружение"
}
