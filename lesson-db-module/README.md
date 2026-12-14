# Модуль Terraform `rds` (RDS Instance / Aurora Cluster)

Универсальный модуль `modules/rds` позволяет создавать как обычный инстанс реляционной базы данных (`aws_db_instance`), так и кластер Amazon Aurora (`aws_rds_cluster` + writer `aws_rds_cluster_instance`) в зависимости от флага `use_aurora`.

## Что создаёт модуль
- **При `use_aurora = false`:** один `aws_db_instance` с поддержкой `multi_az`, авто-расширения диска и шифрования.
- **При `use_aurora = true`:** `aws_rds_cluster` и writer-инстанс `aws_rds_cluster_instance`.
- **В обоих режимах:**
  - `aws_db_subnet_group` по переданным подсетям;
  - `aws_security_group` и ingress/egress правила по порту БД;
  - Parameter Group с настройками `max_connections`, `log_statement` и `work_mem`.

## Пример использования модуля

```hcl
module "rds" {
  source = "./modules/rds"

  name_prefix            = "app-db"
  use_aurora             = false
  engine                 = "postgres"
  engine_version         = "16.4"
  instance_class         = "db.t3.micro"
  multi_az               = false
  vpc_id                 = "vpc-0123456789abcdef0"
  subnet_ids             = ["subnet-111", "subnet-222"]
  allowed_cidr_blocks    = ["10.0.0.0/16"]
  db_name                = "appdb"
  username               = "dbadmin"
  password               = var.db_password
  parameter_group_family = "postgres16"
  max_connections        = "100"
  log_statement          = "ddl"
  work_mem               = "4096"

  tags = {
    Environment = "dev"
  }
}
