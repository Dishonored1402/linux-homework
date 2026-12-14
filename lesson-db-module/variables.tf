variable "aws_region" {
  type        = string
  description = "Регіон AWS"
  default     = "us-west-2"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR-блок VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR публічних підмереж"
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "CIDR приватних підмереж"
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "availability_zones" {
  type        = list(string)
  description = "Зони доступності"
  default     = ["us-west-2a", "us-west-2b"]
}

variable "use_aurora" {
  type        = bool
  description = "Режим БД: false — звичайний RDS instance, true — Aurora Cluster"
  default     = false
}

variable "db_engine" {
  type        = string
  description = "Двигун БД (postgres, mysql)"
  default     = "postgres"
}

variable "db_engine_version" {
  type        = string
  description = "Версія двигуна БД (порожньо — значення за замовчуванням у модулі)"
  default     = ""
}

variable "db_instance_class" {
  type        = string
  description = "Клас інстансу БД"
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  type        = bool
  description = "Multi-AZ для звичайного RDS instance"
  default     = false
}

variable "db_name" {
  type        = string
  description = "Ім'я бази даних"
  default     = "appdb"
}

variable "db_username" {
  type        = string
  description = "Користувач БД"
  default     = "dbadmin"
}

variable "db_password" {
  type        = string
  description = "Пароль адміністратора БД (передається через terraform.tfvars або TF_VAR_db_password)"
  sensitive   = true
}

variable "db_max_connections" {
  type        = string
  description = "Параметр max_connections"
  default     = "100"
}

variable "db_log_statement" {
  type        = string
  description = "Параметр log_statement"
  default     = "ddl"
}

variable "db_work_mem" {
  type        = string
  description = "Параметр work_mem (у kB)"
  default     = "4096"
}

variable "db_name_prefix" {
  type        = string
  description = "Префікс імен для ресурсів БД"
  default     = "app-db"
}
