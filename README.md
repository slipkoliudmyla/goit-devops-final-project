# Фінальний проєкт DevOps CI/CD — AWS
**Автор:** Liudmyla Slipko  
**Гілка:** `final-project`

Навчальний проєкт GoIT: модульна інфраструктура AWS, Kubernetes та GitOps для Django.

## 1. Що реалізовано

| Критерій курсу | Реалізація |
|---|---|
| Архітектура (20) | VPC у 2 AZ, EKS, RDS PostgreSQL (альтернатива Aurora), ECR; S3 + DynamoDB backend |
| Безпека (20) | приватні subnets, Security Group, IAM/IRSA, шифрування, ClusterIP, secrets поза Git |
| CI/CD (30) | Jenkins перевіряє Django, будує та пушить контейнер в ECR, оновлює Helm values у Git; Argo CD синхронізує EKS |
| Моніторинг і автомасштабування (20) | kube-prometheus-stack, Grafana, Prometheus ServiceMonitor, Metrics Server, HPA, Cluster Autoscaler |
| Документація (10) | README, архітектура, покрокові скрипти, чекліст доказів |

Див. [архітектуру](docs/ARCHITECTURE.md), [чекліст перевірки](docs/DEMONSTRATION.md). Компоненти розкладені за модулями Terraform відповідно до структури GoIT (включно з окремим monitoring module).

## 2. Необхідні інструменти

- AWS навчальний акаунт із дозволами створити VPC, EKS, IAM, RDS, ECR, S3, DynamoDB, Secrets Manager та CloudWatch.
- AWS CLI v2, Terraform >= 1.8 (рекомендовано 1.10.5), kubectl та Helm 3, Git, Bash.
- GitHub репозиторій із гілкою `final-project`, доступний Jenkins та Argo CD.
- Docker (опціонально для локальної перевірки).
- AWS CLI має використовувати тільки ваш навчальний профіль; не використовуйте production акаунт.

**Увага:** EKS, EC2, RDS, NAT, storage та інші AWS ресурси платні. Підтверджуйте план перед apply; після демонстрації виконайте destroy. Не залишайте інфраструктуру запущеною.

## 3. Публікація у GitHub

Створіть порожній репозиторій, без README і без автоматичного початкового коміту. У корені Project:

```bash
git init
git checkout -b final-project
git add .
git commit -m "Final DevOps project"
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
git push -u origin final-project
```

Якщо репозиторій уже існує, використайте окрему гілку та не перезаписуйте чужу історію. Для приватного репозиторію дайте ментору доступ; у Jenkins налаштуйте GitHub credentials, в Argo CD — repository credentials (read-only). Не комітьте токени.

## 4. AWS та Terraform

```bash
aws sts get-caller-identity
# Перевірте, що це правильний AWS акаунт.
cp terraform.tfvars.example terraform.tfvars
# Відредагуйте terraform.tfvars: admin_cidr = "<ваш довірений IP>/32",
# aws_region, project_name; git_repo_url = "https://github.com/.../...git".
# Використовувати однакові project_name та aws_region для bootstrap і root.
AWS_REGION=eu-central-1 PROJECT_NAME=goit-devops-final ./scripts/bootstrap.sh
./scripts/deploy.sh
```

Bootstrap створює за допомогою Terraform S3 bucket із versioning, шифруванням, public-access block і DynamoDB lock table. Для root використовується partial S3 backend. Bootstrap state зберігається локально; його треба берегти та не публікувати. Окремі стадії apply потрібні, щоб Kubernetes/Helm провайдери не намагалися встановити chart до створення EKS.

Вручну те саме:

```bash
terraform init -backend-config=backend.hcl
terraform validate
terraform plan -var='deploy_platform=false' -var='deploy_application=false'
terraform apply -var='deploy_platform=false' -var='deploy_application=false'
aws eks update-kubeconfig --region "$(terraform output -raw region)" --name "$(terraform output -raw cluster_name)"
kubectl get nodes
terraform apply -var='deploy_platform=true' -var='deploy_application=false'
```

Chart versions можна закріпити в terraform.tfvars після перевірки доступних версій (за замовчуванням Helm використовує поточний chart). RDS за замовчуванням, щоб використати Aurora, оберіть `database_type = "aurora"` і сумісний клас `db_instance_class`, наприклад db.r6g.large, та перевірте ціну.

## 5. Jenkins: CI

```bash
kubectl get all -n jenkins
kubectl -n jenkins port-forward svc/jenkins 8080:8080
# В іншому терміналі витягніть пароль, не публікуйте його.
kubectl -n jenkins get secret jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d; echo
terraform output -raw ecr_repository_url
```

1. Відкрийте http://localhost:8080. Увійдіть як admin з паролем із Secret.
2. Manage Jenkins > Credentials > System > Global credentials: додайте Username with password. Username — ваш GitHub username, password — токен з мінімальним доступом на читання/запис **лише цього репозиторію**, ID: `github-credentials`.
3. New Item > Pipeline > назва `django-ci`. Pipeline script from SCM → Git → URL вашого репозиторію, credentials `github-credentials`, branch `*/final-project`, Script Path `Django/Jenkinsfile`. Збережіть.
4. Перший запуск може лише зареєструвати Jenkins parameters і зупинитися через порожній ECR. Далі Build with Parameters: ECR_REPOSITORY = результат Terraform output (без схеми), GIT_BRANCH = final-project.
5. Очікуйте послідовні Stage: Checkout, Django tests, Build and push immutable image, Update GitOps deployment. GitOps commit оновлює repository і tag у Helm values. CI не деплоїть через kubectl; деплой виконує Argo. Для навчальної демонстрації запуск вручну; при автоматичному webhook налаштуйте ігнорування GitOps комітів [skip ci], щоб уникнути циклу.

## 6. Argo CD: CD

```bash
kubectl get all -n argocd
kubectl -n argocd port-forward svc/argocd-server 8081:443
# пароль адміністратора:
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

Відкрийте https://localhost:8081, admin. Самопідписаний сертифікат локального port-forward — очікуваний. Для приватного repo додайте Settings > Repositories > Connect Repo (HTTPS), URL той самий, read-only credentials. Після успішного Jenkins build переконайтеся, що `git_repo_url` у terraform.tfvars заданий, і виконайте:

```bash
./scripts/enable-app.sh
kubectl -n argocd get application django-app
kubectl -n django get pods,svc,hpa
kubectl -n django port-forward svc/django-app 8000:80
```

Перевірте http://localhost:8000/, /healthz/, /readyz/, /metrics/. Очікується `"database":"connected"` із /readyz/. Argo CD має показати Synced та Healthy після синхронізації реального ECR образу. Значення REPLACE_BY_CI у початкових Helm values призначено для заміни пайплайном **до** створення Application.

## 7. Grafana, Prometheus, HPA

```bash
kubectl get all -n monitoring
kubectl -n monitoring port-forward svc/grafana 3000:80
# Пароль:
kubectl -n monitoring get secret grafana -o jsonpath='{.data.admin-password}' | base64 -d; echo
# Prometheus (в окремому терміналі):
kubectl -n monitoring port-forward svc/monitoring-prometheus 9090:9090
kubectl top nodes
kubectl -n django top pods
kubectl -n django get hpa
kubectl -n kube-system get deployment -l app.kubernetes.io/name=aws-cluster-autoscaler
```

Grafana: http://localhost:3000, користувач admin. Вбудовані dashboards — Kubernetes / Compute Resources / Namespace (Pods) та Nodes. У Grafana Explore / Prometheus UI перевірте:
- `up{namespace="django"}`
- `sum(rate(django_http_requests_total[2m]))`
- `histogram_quantile(0.95, sum by (le) (rate(django_http_request_duration_seconds_bucket[5m])))`
- `kube_horizontalpodautoscaler_status_current_replicas{namespace="django"}`

Навантаження на app лише в навчальному кластері (використайте локальний port-forward та зупиніть Ctrl+C):
```bash
while true; do for i in $(seq 1 20); do curl -fsS http://localhost:8000/ >/dev/null & done; wait; done
```
У другому терміналі: `kubectl -n django get hpa -w`. Зростання реплік очікується, якщо CPU перевищує 60% від request тривалий час; невелике навантаження може не досягти порогу. Показуйте фактичні значення, а не вигадані показники.

## 8. Локальна перевірка

```bash
cd Django
docker compose up --build -d
curl http://localhost:8000/readyz/
curl http://localhost:8000/metrics/
docker compose down -v
```

Або без Docker (SQLite):
```bash
cd Django
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cd app
DJANGO_DEBUG=true python manage.py check
DJANGO_DEBUG=true python manage.py test config
```

## 9. Перевірка доказів і прибирання

```bash
./scripts/verify.sh
./scripts/destroy.sh
```

Під час cleanup спочатку видаляється GitOps Application, потім Helm releases та Secret, нарешті root AWS stack. Не видаляйте backend раніше root stack. Переконайтеся, що всі ресурси основної інфраструктури видалено. Backend зберігає історію state; для повного видалення лише після перевірки та резервної копії state потрібно окремо очистити **всі версії** об'єктів у S3 (у консолі AWS, перевірити точний bucket) та виконати `terraform -chdir=bootstrap destroy`. За замовчуванням force_destroy=false захищає state bucket від ненавмисного видалення. Не видаляйте чужі ресурси.

## Статус виконання

В архіві надано вихідний код проєкту та інструкції. Фактичні результати AWS apply, Jenkins builds, Argo CD sync і Grafana metrics мають бути відтворені у вашому AWS акаунті; скриншоти чи логи не симульовано. Докладніше — docs/DEMONSTRATION.md.
