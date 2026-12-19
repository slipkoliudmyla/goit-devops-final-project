# Архітектура

```mermaid
flowchart LR
  Dev[Developer / GitHub final-project] -->|checkout| Jenkins[Jenkins CI]
  Jenkins -->|test Django| Tests[Python unit tests]
  Jenkins -->|build + push, IRSA| ECR[(Private ECR)]
  Jenkins -->|commit image tag| Dev
  Dev -->|GitOps source| Argo[Argo CD]
  Argo -->|Helm reconciliation| Pods[Django pods / Service / HPA]
  ECR -->|pull, node IAM| Pods
  Pods -->|5432 / TLS| RDS[(Private PostgreSQL)]
  Pods -->|/metrics| Prometheus[Prometheus]
  Prometheus --> Grafana[Grafana dashboards]
  Metrics[Metrics Server] --> HPA[CPU-based autoscaling]
  HPA --> Pods
  Autoscaler[Cluster Autoscaler / IRSA] --> EKS
  Terraform[Terraform] --> State[(S3 + DynamoDB)]
  Terraform --> VPC[VPC: two AZs]
  VPC --> EKS[EKS control plane + private workers]
  EKS --> Jenkins
  EKS --> Argo
  EKS --> Pods
  EKS --> Prometheus
  VPC --> RDS
```

## Мережа та IAM

- VPC 10.40.0.0/16, дві Availability Zones; public subnets містять NAT та Internet Gateway, приватні subnets використовуються EKS; окремі database subnets не мають Internet route.
- EKS API доступний із довіреного CIDR та приватної мережі; вузли не мають public IP. Сервіси мають тип ClusterIP; для перевірки використовується kubectl port-forward.
- IAM cluster/node/CSI/Jenkins розділені. Jenkins використовує IRSA з доступом на push тільки в проєктний ECR; без довготривалих AWS access keys.
- Секрет RDS згенерований AWS Secrets Manager. Terraform читає його лише для створення Kubernetes Secret; state шифрований, але містить секрети, тому доступ до нього обмежується. Не додавайте state в Git.
- RDS encrypted storage, SSL для PostgreSQL, окремий SG доступний тільки з групи EKS. Контейнер Django працює non-root, має read-only filesystem, resource limits та probes.

## Компроміси навчального середовища

Один NAT Gateway та single-AZ RDS знижують вартість, але не забезпечують повноцінну HA бази/egress. Node group має min/max 2–5 вузлів, Cluster Autoscaler може масштабувати EC2 при нестачі ресурсів, а HPA змінює кількість pod'ів за CPU. Jenkins використовує непристроєвий Kaniko без привілейованого Docker socket; release v1.23.2 історичний, для промислового використання слід перейти на підтримуваний builder (наприклад rootless BuildKit). AWS секрет RDS може ротуватися: після ротації повторно застосуйте Terraform та виконайте rollout Django. Публічний доступ не відкривається.
