output "endpoint" {
  description = "Основний endpoint для підключення до БД"
  value       = var.use_aurora ? aws_rds_cluster.this[0].endpoint : aws_db_instance.this[0].address
}

output "reader_endpoint" {
  description = "Reader endpoint (тільки для Aurora)"
  value       = var.use_aurora ? aws_rds_cluster.this[0].reader_endpoint : null
}

output "port" {
  description = "Порт бази даних"
  value       = local.db_port
}

output "db_name" {
  description = "Ім'я бази даних"
  value       = var.db_name
}

output "security_group_id" {
  description = "ID Security Group бази даних"
  value       = aws_security_group.this.id
}

output "subnet_group_name" {
  description = "Ім'я DB Subnet Group"
  value       = aws_db_subnet_group.this.name
}

output "identifier" {
  description = "Ідентифікатор кластера або інстансу БД"
  value       = var.use_aurora ? aws_rds_cluster.this[0].cluster_identifier : aws_db_instance.this[0].identifier
}
