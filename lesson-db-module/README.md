# Модуль Terraform `rds` (RDS Instance / Aurora Cluster)

Зроблено універсальний модуль `modules/rds`, який залежно від прапора `use_aurora` підіймає або звичайний інстанс бази даних (`aws_db_instance`), або кластер Aurora (`aws_rds_cluster` та writer-інстанс `aws_rds_cluster_instance`).

## Що створює модуль

- При `use_aurora = false`: один інстанс `aws_db_instance` з підтримкою `multi_az`, авторозширення диска та шифрування.
- При `use_aurora = true`: кластер `aws_rds_cluster` і writer-інстанс `aws_rds_cluster_instance`.
- В обох режимах:
  - `aws_db_subnet_group` за переданими підмережами;
  - `aws_security_group` та правила ingress/egress для порту БД;
  - Parameter Group з параметрами `max_connections`, `log_statement` та `work_mem`.

## Приклад використання модуля

module "rds" {
  source = "./modules/rds"

  name_prefix         = "app-db"
  use_aurora          = false
  engine              = "postgres"
  engine_version      = ""
  instance_class      = "db.t3.micro"
  multi_az            = false
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
  db_name             = "appdb"
  username            = "dbadmin"
  password            = var.db_password
  max_connections     = "100"
  log_statement       = "ddl"
  work_mem            = "4096"

  tags = {
    Project = "linux-homework"
    Lesson  = "db-module"
  }
}

## Як змінити тип БД, engine, версію та клас інстансу

- Звичайна RDS або Aurora: ставте `use_aurora = false` для звичайного інстансу або `use_aurora = true` для кластера Aurora з writer-інстансом.
- Зміна `engine` та версії: у `db_engine` можна вказати `postgres` або `mysql`. Якщо `db_engine_version` та `parameter_group_family` залишити порожніми (`""`), модуль автоматично підбере сумісну версію та сімейство параметрів під обраний режим. Якщо потрібна конкретна версія — вкажіть її у `db_engine_version`.
- Зміна класу інстансу та Multi-AZ: змінюйте `db_instance_class` (наприклад, `db.t3.micro`, `db.t3.small`, `db.t3.medium`), а для звичайного RDS за потреби вмикайте `db_multi_az = true`.
- Параметри БД: значення `db_max_connections`, `db_log_statement` та `db_work_mem` (у kB) передаються у Parameter Group.

## Змінні модуля `modules/rds`

- `name_prefix` (`string`, за замовчуванням `"app-db"`): префікс назв ресурсів БД.
- `use_aurora` (`bool`, за замовчуванням `false`): `false` — звичайний RDS instance, `true` — Aurora cluster + writer.
- `engine` (`string`, за замовчуванням `"postgres"`): двигун БД (`postgres`, `mysql` або aurora-двигун).
- `engine_version` (`string`, за замовчуванням `""`): версія двигуна (якщо порожньо — підбирається автоматично).
- `instance_class` (`string`, за замовчуванням `"db.t3.micro"`): клас інстансу БД.
- `multi_az` (`bool`, за замовчуванням `false`): увімкнути Multi-AZ для звичайного RDS instance.
- `vpc_id` (`string`): ID VPC.
- `subnet_ids` (`list(string)`): список ID підмереж (мінімум 2).
- `allowed_cidr_blocks` (`list(string)`, за замовчуванням `[]`): CIDR-блоки, яким дозволено доступ до БД.
- `allowed_security_group_ids` (`list(string)`, за замовчуванням `[]`): ID Security Groups, яким дозволено доступ до БД.
- `db_name` (`string`, за замовчуванням `"appdb"`): назва бази даних.
- `username` (`string`, за замовчуванням `"dbadmin"`): ім'я користувача БД.
- `password` (`string`, `sensitive`): пароль користувача БД (від 8 символів).
- `allocated_storage` (`number`, за замовчуванням `20`): розмір диска в ГБ (для звичайного RDS).
- `max_allocated_storage` (`number`, за замовчуванням `100`): максимум авторозширення диска в ГБ (для звичайного RDS).
- `port` (`number`, за замовчуванням `0`): порт БД (`0` — `5432` або `3306` автоматично).
- `parameter_group_family` (`string`, за замовчуванням `""`): сімейство Parameter Group (якщо порожньо — автовибір).
- `max_connections` (`string`, за замовчуванням `"100"`): параметр `max_connections`.
- `log_statement` (`string`, за замовчуванням `"ddl"`): параметр `log_statement`.
- `work_mem` (`string`, за замовчуванням `"4096"`): параметр `work_mem` у kB.
- `backup_retention_period` (`number`, за замовчуванням `7`): кількість днів зберігання бекапів.
- `skip_final_snapshot` (`bool`, за замовчуванням `true`): пропускати фінальний снапшот при видаленні.
- `tags` (`map(string)`, за замовчуванням `{}`): теги для ресурсів.

## Перевірка та видалення ресурсів

terraform fmt -recursive
terraform validate
terraform plan
terraform destroy

Після перевірки обов'язково виконуйте `terraform destroy`, щоб не витрачати кошти в AWS. Якщо використовується S3-бекенд, видалення S3-бакета та DynamoDB-таблиці також прибирає сховище стейту.
