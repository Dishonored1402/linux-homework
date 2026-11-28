# Домашнє завдання №7: Вивчення Helm (Terraform + AWS EKS + Helm)

У межах завдання підготовлено інфраструктуру в AWS (`us-west-2`) за допомогою Terraform (`s3-backend` з DynamoDB, `vpc`, `ecr`, `eks`), завантажено Docker-образ Django-застосунку (з гілки `lesson-4`) до приватного репозиторію ECR та реалізовано Helm-чарт `django-app` із `Deployment`, `Service` (`LoadBalancer`), `ConfigMap`, `HPA` (масштабування від 2 до 6 реплік при навантаженні > 70%) і `postgres`.

## Структура проєкту

`lesson-7/` містить `main.tf`, `backend.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars`, `README.md`, `modules/` (`s3-backend`, `vpc`, `ecr`, `eks`) та `charts/django-app/` (`Chart.yaml`, `values.yaml`, `templates/configmap.yaml`, `templates/deployment.yaml`, `templates/service.yaml`, `templates/hpa.yaml`, `templates/postgres.yaml`).

## 1. Розгортання інфраструктури (Terraform)

`terraform init` -> `terraform plan` -> `terraform apply -auto-approve`.

## 2. Docker-образ Django та ECR

Образ зібрано з гілки `lesson-4` та завантажено у `805370708030.dkr.ecr.us-west-2.amazonaws.com/lesson-7-ecr`.

## 3. EKS та Helm-чарт `django-app`

`aws eks update-kubeconfig --region us-west-2 --name lesson-7-eks`, `kubectl get nodes`, `helm lint ./charts/django-app`, `helm upgrade --install django-app ./charts/django-app`, `kubectl get pods,svc,cm,hpa`.

- `configmap.yaml` — змінні середовища з теми 4, підключаються через `envFrom`.
- `deployment.yaml` — розгортання Django з ECR з підключеним `ConfigMap`.
- `service.yaml` — сервіс типу `LoadBalancer`.
- `hpa.yaml` — масштабування від `2` до `6` подів при навантаженні `> 70%`.
- `postgres.yaml` — маніфест PostgreSQL.
- Примітка щодо `t3.micro`: при перевірці виявлено обмеження по IP/ресурсах при одночасному запуску БД та додаткових реплік.

## 4. Очищення ресурсів та здача

`helm uninstall django-app` та `terraform destroy -auto-approve`. Код і `README.md` у гілці `lesson-7` GitHub, архів у форматі `ДЗ7_ПІБ.zip`.
