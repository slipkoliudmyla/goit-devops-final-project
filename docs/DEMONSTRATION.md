# Чекліст демонстрації та здачі

Цей документ — перелік очікуваних перевірок; не є доказом проведення AWS deploy.

| Крок | Доказ, який потрібно зберегти після реального запуску |
|---|---|
| Backend | `terraform init` успішний, S3 versioning, DynamoDB table |
| AWS | `terraform apply` результат, VPC/private subnets, EKS nodes, RDS private, ECR |
| EKS | `kubectl get nodes`, `kubectl get all -n jenkins`, `kubectl get all -n argocd`, `kubectl get all -n monitoring` |
| CI | Jenkins Build → успішні stages, ECR image tag, новий Git commit |
| CD | Argo CD Application Synced/Healthy, `kubectl get all -n django` |
| Database | /readyz/ → database connected |
| Monitoring | Grafana dashboard, Prometheus query up і Django metrics |
| Autoscaling | `kubectl top pods` та `kubectl get hpa -w` до й під час навантаження |
| Cleanup | Terraform destroy result, перевірка ресурсів та billing |

Точні команди port-forward наведено в README за вимогами GoIT. Збережіть тільки скриншоти без паролів, токенів або інших приватних значень. Архів для здачі: final_DevOps_Liudmyla_Slipko.zip. Посилання: https://github.com/<username>/<repo>/tree/final-project (замініть на реальне).
