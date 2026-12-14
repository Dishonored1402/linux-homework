variable "name_prefix" {
  type        = string
  description = "Префікс імен для ресурсів БД"
  default     = "app-db"
}

variable "use_aurora" {
  type        = bool
  description = "true — Aurora Cluster + writer; false — звичайний aws_db_instance"
  default     = false
}

variable "engine" {
  type        = string
  description = "Двигун БД: postgres або mysql (для Aurora автоматично обирається aurora-postgresql / aurora-mysql, якщо передано postgres / mysql)"
  default     = "postgres"
}

variable "engine_version" {
  type        = string
  description = "Версія двигуна БД (якщо порожньо — підставляється сумісна версія за замовчуванням для обраного режиму)"
  default     = ""
}

variable "instance_class" {
  type        = string
  description = "Клас інстансу БД (наприклад, db.t3.micro для RDS або db.t3.medium для Aurora)"
  default     = "db.t3.micro"
}

variable "multi_az" {
  type        = bool
  description = "Увімкнути Multi-AZ для звичайного RDS instance"
  default     = false
}

variable "vpc_id" {
  type        = string
  description = "ID VPC"
}

variable "subnet_ids" {
  type        = list(string)
  description = "Список ID приватних підмереж для DB Subnet Group (мінімум 2 у різних AZ)"

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Для DB Subnet Group потрібно передати щонайменше 2 підмережі у різних зонах доступності."
  }
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  description = "CIDR-блоки, яким дозволено підключення до БД"
  default     = []
}

variable "allowed_security_group_ids" {
  type        = list(string)
  description = "ID Security Groups, яким дозволено підключення до БД"
  default     = []
}

variable "db_name" {
  type        = string
  description = "Назва бази даних"
  default     = "appdb"
}

variable "username" {
  type        = string
  description = "Ім'я адміністратора БД"
  default     = "dbadmin"
}

variable "password" {
  type        = string
  description = "Пароль адміністратора БД (мінімум 8 символів)"
  sensitive   = true

  validation {
    condition     = length(var.password) >= 8
    error_message = "Пароль БД повинен містити щонайменше 8 символів (вимога AWS RDS/Aurora)."
  }
}

variable "allocated_storage" {
  type        = number
  description = "Початковий розмір диска в ГБ (тільки для звичайного RDS)"
  default     = 20
}

variable "max_allocated_storage" {
  type        = number
  description = "Ліміт авторозширення диска в ГБ (тільки для звичайного RDS)"
  default     = 100
}

variable "port" {
  type        = number
  description = "Порт БД (0 — стандартний порт: 5432 для PostgreSQL, 3306 для MySQL)"
  default     = 0
}

variable "parameter_group_family" {
  type        = string
  description = "Сімейство Parameter Group (якщо порожньо — обирається автоматично під engine та use_aurora)"
  default     = ""
}

variable "max_connections" {
  type        = string
  description = "Значення параметра max_connections"
  default     = "100"
}

variable "log_statement" {
  type        = string
  description = "Значення параметра log_statement (none, ddl, mod, all)"
  default     = "ddl"
}

variable "work_mem" {
  type        = string
  description = "Значення параметра work_mem у кілобайтах"
  default     = "4096"
}

variable "backup_retention_period" {
  type        = number
  description = "Кількість днів зберігання резервних копій"
  default     = 7
}

variable "skip_final_snapshot" {
  type        = bool
  description = "Пропускати фінальний снапшот під час видалення"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Теги для ресурсів модуля"
  default     = {}
}
