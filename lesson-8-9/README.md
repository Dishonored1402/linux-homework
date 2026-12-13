# Домашнє завдання: Вивчення Argo CD + CI/CD (Jenkins + Terraform + ECR + Helm + Argo CD)

Цей проєкт об'єднує інструменти з попередніх тем курсу (**Terraform, VPC, ECR, EKS, Helm, Docker/Django, Jenkins CI та Argo CD**) у єдиний автоматизований CI/CD-конвеєр.

---

## Архітектура та схема CI/CD

```text
[Django app + Dockerfile + Jenkinsfile]
                │
                ▼ (push / запуск job)
       [Jenkins (K8s Agent: Kaniko + Git)]
         ├── 1. Збирає Docker-образ із Dockerfile
         ├── 2. Пушить образ у Amazon ECR із тегом BUILD_NUMBER-GIT_COMMIT (через IRSA)
         └── 3. Оновлює image.tag у values.yaml GitOps-репозиторію та пушить у гілку проєкту
                                                      │
                                                      ▼
                                        [Argo CD в EKS (через Helm)]
                                                      │
                                                      ▼
                                        [Deployment / Service / ConfigMap у кластері]
```

> **Примітка щодо структури:** конфігурація Argo CD та застосунку описується через Helm-чарт у `modules/argo_cd/charts/` (`Repository` та `Application`).

---

## 1. Як застосувати Terraform

Віддалений стейт зберігається в **S3** із блокуванням через **DynamoDB** (`backend.tf`). При першому створенні бакета й таблиці блокувань інфраструктура розгортається поетапно.

### Крок 1. Підготовка змінних

Створіть локальний файл `terraform.tfvars` (доданий до `.gitignore`, у репозиторій не комітиться):

```hcl
jenkins_admin_password = "your-strong-password"
gitops_repo_url        = "https://github.com/Dishonored1402/linux-homework.git"
gitops_repo_branch     = "lesson-8-9"
gitops_repo_username   = "Dishonored1402"
gitops_repo_password   = "your-github-token"
```

### Крок 2. Створення S3-бекенду та міграція стейту

Тимчасово закоментуйте блок `backend "s3"` у `backend.tf` та створіть бакет і таблицю блокувань:

```bash
terraform init
terraform apply -target=module.s3_backend
```

Поверніть блок `backend "s3"` у `backend.tf` і перенесіть локальний стейт у S3:

```bash
terraform init -migrate-state
```

### Крок 3. Розгортання всієї інфраструктури

Застосуйте конфігурацію для створення VPC, ECR, EKS (з OIDC та IRSA для Kaniko), AWS EBS CSI Driver, Jenkins (з JCasC) та Argo CD:

```bash
terraform apply
```

### Крок 4. Видалення ресурсів після перевірки

Щоб уникнути зайвих витрат у AWS після завершення тестування, видаліть інфраструктуру:

```bash
terraform destroy
```

---

## 2. Як перевірити Jenkins job

### Крок 1. Доступ до веб-інтерфейсу Jenkins

Відкрийте port-forward до сервісу Jenkins у кластері:

```bash
kubectl port-forward svc/jenkins -n jenkins 8080:8080
```

Перейдіть у браузері за адресою `http://localhost:8080` та увійдіть:
- **Логін:** `admin`
- **Пароль:** значення з `terraform output -raw jenkins_admin_password` (або вказане у `terraform.tfvars`).

### Крок 2. Перевірка налаштувань та запуск Pipeline

Креденшел `gitops-creds` та pipeline job налаштовуються автоматично через **JCasC**, а доступ агента `kaniko-git` до Amazon ECR реалізовано через **IRSA** (IAM-роль для ServiceAccount `jenkins`).

Запустіть Pipeline job та перевірте у **Console Output** три послідовні етапи:
1. **Checkout App** — завантаження коду Django та `Dockerfile`.
2. **Build & Push with Kaniko** — збірка образу та публікація в Amazon ECR із унікальним тегом `${BUILD_NUMBER}-${GIT_COMMIT}`.
3. **Update Helm values.yaml in GitOps Repo** — оновлення поля `tag` у `lesson-8-9/charts/django-app/values.yaml` та пуш нового коміту.

---

## 3. Як побачити результат в Argo CD

### Крок 1. Вхід у панель Argo CD

Відкрийте port-forward до Argo CD Server:

```bash
kubectl port-forward svc/argocd-server -n argocd 8443:443
```

Отримайте команду для початкового пароля адміністратора через output Terraform (`argocd_admin_password_command`) та виконайте її:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

Відкрийте `https://localhost:8443` і увійдіть під логіном `admin` та отриманим паролем.

### Крок 2. Перевірка синхронізації застосунку

- У списку застосунків Argo CD виберіть **`django-app`** — статус синхронізації має бути **`Synced`**, а стан здоров'я — **`Healthy`**.
- У графі ресурсів застосунку переконайтеся, що створені `Deployment`, `Service` та `ConfigMap` (а також `HorizontalPodAutoscaler`, якщо `autoscaling.enabled` увімкнено у `values.yaml`), а образ у `Deployment` відповідає новому тегу з `values.yaml`.

Додатково можна перевірити стан ресурсів у кластері через CLI:

```bash
kubectl get svc,hpa,pods -n django-app
```

**Очікуваний результат:** поди `django-app` у статусі `Running`, `Service` типу `ClusterIP` на порту `8000` (згідно з `charts/django-app/values.yaml`) та синхронізований стан в Argo CD.
