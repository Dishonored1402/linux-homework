output "db_identifier" {
  description = "Идентификатор RDS инстанса или Aurora кластера"
  value       = module.rds.identifier
}

output "db_endpoint" {
  description = "Основной endpoint для подключения к БД"
  value       = module.rds.endpoint
}

output "db_reader_endpoint" {
  description = "Reader endpoint для Aurora"
  value       = module.rds.reader_endpoint
}

output "db_port" {
  description = "Порт БД"
  value       = module.rds.port
}

output "db_name" {
  description = "Имя БД"
  value       = module.rds.db_name
}

output "db_security_group_id" {
  description = "ID Security Group БД"
  value       = module.rds.security_group_id
}

output "db_subnet_group_name" {
  description = "Имя DB Subnet Group"
  value       = module.rds.subnet_group_name
}
