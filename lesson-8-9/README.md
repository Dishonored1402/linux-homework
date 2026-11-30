# Домашнє завдання: Вивчення Argo CD + CD (Jenkins + Terraform + ECR + Helm + Argo CD)

Цей проєкт об'єднує інструменти з попередніх тем курсу (Terraform, EKS, Helm, Docker/Django, Jenkins CI та Argo CD) у єдиний CI/CD-процес.

## Архітектура та схема CI/CD

```text
[Django app + Dockerfile + Jenkinsfile]
                │
                ▼ (push / запуск job)
       [Jenkins (K8s Agent: Kaniko + Git)]
         ├── 1. Збирає образ із Dockerfile
         ├── 2. Пушить тег у Amazon ECR
         └── 3. Оновлює image.tag у values.yaml іншого Git-репозиторію та пушить у main
                                                      │
                                                      ▼
                                        [Argo CD в EKS (через Helm)]
                                                      │
                                                      ▼
                                        [Deployment / Service / ConfigMap у кластері]
Примітка щодо структури: у ТЗ в modules/argo_cd/ вказано файл jenkins.tf, у цій роботі він названий argo_cd.tf для логічності. У modules/argo_cd/charts/ лежить Helm-чарт, який створює Repository та Application в Argo CD.

1. Як застосувати Terraform
Стейт зберігається у S3 з блокуванням через DynamoDB (backend.tf), але на новому акаунті бакет і таблиця спочатку створюються модулем s3-backend. Порядок дій такий:

Підготувати локальний файл terraform.tfvars (не додавати у git):

Terraform
jenkins_admin_password = "your-strong-password"
gitops_repo_url        = "[https://github.com/YOUR_USER/YOUR_GITOPS_REPO.git](https://github.com/YOUR_USER/YOUR_GITOPS_REPO.git)"
Спочатку закоментувати блок backend "s3" у backend.tf (або ініціалізувати з локальним стейтом), виконати:

Bash
terraform init
terraform apply -target=module.s3_backend
Повернути блок backend "s3" у backend.tf і мігрувати стейт у S3:

Bash
terraform init -migrate-state
Застосувати решту інфраструктури (VPC, ECR, EKS, CSI driver, Jenkins та Argo CD через Helm):

Bash
terraform apply
Після завершення перевірок вимкнути ресурси, щоб не витрачати кошти в AWS:

Bash
terraform destroy
2. Як перевірити Jenkins job
Прокинути порт до сервісу Jenkins у кластері:

Bash
kubectl port-forward svc/jenkins -n jenkins 8080:8080
Відкрити http://localhost:8080, увійти під admin і паролем із terraform output -raw jenkins_admin_password (або заданим у terraform.tfvars).

Переконатися, що в Jenkins налаштовані credentials:

доступ до AWS ECR (через IAM / secret ecr-docker-config у pod-шаблоні kaniko-git),

gitops-creds (username/password або токен для пушу в main репозиторію з values.yaml).

Запустити Pipeline job за Jenkinsfile (або зробити пуш у репозиторій застосунку).

У логах збірки перевірити три етапи:

Checkout App — підтягнувся код і Dockerfile;

Build & Push with Kaniko — образ зібрався і запушився в ECR з новим тегом;

Update Helm values.yaml in GitOps Repo — оновився tag у charts/django-app/values.yaml і з'явився новий коміт у main.

3. Як побачити результат в Argo CD
Прокинути порт до Argo CD Server:

Bash
kubectl port-forward svc/argocd-server -n argocd 8443:443
Відкрити https://localhost:8443, логін admin, пароль отримати командою:

Bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo
В інтерфейсі Argo CD відкрити застосунок django-app — статус має бути Synced і Healthy, а версія образу в Deployment має відповідати новому тегу з values.yaml.

Додатково можна перевірити ресурси напряму через kubectl:

Bash
kubectl get all -n django-app
