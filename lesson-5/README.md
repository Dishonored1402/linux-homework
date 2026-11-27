# Домашнє завдання №5 — IaC (Terraform)

Проєкт створює інфраструктуру в AWS (`us-west-2`) за допомогою модулів Terraform: віддалений бекенд для стейтів (S3 + DynamoDB), мережу VPC та репозиторій ECR.

## Структура проєкту

- `main.tf` — підключення модулів та налаштування провайдера AWS.
- `backend.tf` — конфігурація віддаленого бекенду S3 з блокуванням через DynamoDB.
- `outputs.tf` — виведення ключових ресурсів після застосування конфігурації.
- `modules/s3-backend/` — створення S3-бакета з версіюванням і шифруванням та таблиці `terraform-locks` у DynamoDB.
- `modules/vpc/` — створення VPC (`10.0.0.0/16`), 3 публічних та 3 приватних підмереж, Internet Gateway, NAT Gateway і Route Tables.
- `modules/ecr/` — створення репозиторію `lesson-5-ecr` з автоматичним скануванням образів (`scan_on_push = true`) та політикою доступу.
- `README.md` — опис проєкту та команд роботи з Terraform.

## Команди для роботи

```bash
terraform init
terraform plan
terraform apply
terraform destroy


