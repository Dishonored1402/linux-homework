# Домашнє завдання №7: Вивчення Helm (Terraform + AWS EKS + Helm)

У межах завдання розгорнуто інфраструктуру в AWS (`us-west-2`) за допомогою Terraform (`s3-backend` з DynamoDB, `vpc`, `ecr`, `eks`), зібрано та завантажено Docker-образ Django-застосунку (з гілки `lesson-4`) до приватного репозиторію ECR, а також реалізовано Helm-чарт `django-app` із `Deployment`, `Service` (`LoadBalancer`), `ConfigMap`, `HPA` та `PostgreSQL`.

## Структура проєкту

```text
lesson-7/
├── main.tf
├── backend.tf
├── outputs.tf
├── README.md
├── modules/
│   ├── s3-backend/
│   ├── vpc/
│   ├── ecr/
│   └── eks/
└── charts/
    └── django-app/
        ├── Chart.yaml
        ├── values.yaml
        └── templates/
            ├── configmap.yaml
            ├── deployment.yaml
            ├── service.yaml
            ├── hpa.yaml
            └── postgres.yaml
```
## 1. Розгортання інфраструктури (Terraform)
Оскільки backend.tf використовує S3-бакет і таблицю DynamoDB з цього ж конфігу (modules/s3-backend), перший запуск виконується у два етапи:

Тимчасово без backend.tf: terraform init та terraform apply -target=module.s3_backend -auto-approve.

Повернути backend.tf, виконати terraform init -migrate-state, terraform plan та terraform apply -auto-approve.

## 2. Збірка та завантаження Docker-образу Django у ECR
Образ зібрано з коду гілки lesson-4 та завантажено до приватного репозиторію 805370708030.dkr.ecr.us-west-2.amazonaws.com/lesson-7-ecr через aws ecr get-login-password, docker build, docker tag і docker push.

## 3. Підключення до EKS та деплой через Helm
Команди: aws eks update-kubeconfig --region us-west-2 --name lesson-7-eks, kubectl get nodes, helm lint ./charts/django-app, helm upgrade --install django-app ./charts/django-app, kubectl get pods,svc,cm,hpa.

configmap.yaml — змінні середовища з теми 4 підключаються до застосунку через envFrom.

deployment.yaml — розгортання Django з ECR з підключеним ConfigMap та resources.

service.yaml — сервіс типу LoadBalancer (порт 8000).

hpa.yaml — масштабування від 2 до 6 реплік при навантаженні CPU > 70%.

postgres.yaml — шаблон PostgreSQL (у values.yaml за замовчуванням postgres.enabled: false).

Примітка щодо t3.micro: на нодах t3.micro діють обмеження AWS VPC CNI по IP/ENI та пам'яті, тому при одночасному запуску БД і масштабуванні реплік виникає нестача ресурсів; для перевірки чарту БД вимкнена у values.yaml.

## 4. Очищення ресурсів AWS
Після перевірки інфраструктуру видалено командами helm uninstall django-app та terraform destroy -auto-approve.
