provider "aws" {
  region = var.aws_region
  default_tags {
    tags = { Project = var.project_name, ManagedBy = "Terraform", Environment = "training" }
  }
}

# Exec authentication refreshes short-lived EKS tokens on demand.
provider "kubernetes" {
  host                   = module.eks.endpoint
  cluster_ca_certificate = base64decode(module.eks.certificate_authority_data)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command = "aws"
    args = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.aws_region]
  }
}
provider "helm" {
  kubernetes {
    host                   = module.eks.endpoint
    cluster_ca_certificate = base64decode(module.eks.certificate_authority_data)
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command = "aws"
      args = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.aws_region]
    }
  }
}

module "vpc" {
  source = "./modules/vpc"
  name = var.project_name
}
module "ecr" {
  source = "./modules/ecr"
  name = var.project_name
}
module "eks" {
  source = "./modules/eks"
  name = var.project_name
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids = module.vpc.public_subnet_ids
  admin_cidr = var.admin_cidr
  kubernetes_version = var.kubernetes_version
  instance_type = var.node_instance_type
  desired_size = var.node_desired_size
  ecr_repository_arn = module.ecr.repository_arn
}
module "rds" {
  source = "./modules/rds"
  name = var.project_name
  vpc_id = module.vpc.vpc_id
  subnet_ids = module.vpc.database_subnet_ids
  node_security_group_id = module.eks.cluster_security_group_id
  database_type = var.database_type
  instance_class = var.db_instance_class
}

module "jenkins" {
  count = var.deploy_platform ? 1 : 0
  source = "./modules/jenkins"
  chart_version = var.jenkins_chart_version
  agent_role_arn = module.eks.jenkins_role_arn
  depends_on = [module.eks]
}
module "argo_cd" {
  count = var.deploy_platform ? 1 : 0
  source = "./modules/argo_cd"
  chart_version = var.argocd_chart_version
  repo_url = var.git_repo_url
  target_revision = var.git_branch
  create_application = var.deploy_application
  depends_on = [module.eks]
}
module "monitoring" {
  count = var.deploy_platform ? 1 : 0
  source = "./modules/monitoring"
  chart_version = var.monitoring_chart_version
  metrics_server_chart_version = var.metrics_server_chart_version
  autoscaler_chart_version = var.autoscaler_chart_version
  cluster_name = module.eks.cluster_name
  cluster_version = module.eks.cluster_version
  aws_region = var.aws_region
  autoscaler_role_arn = module.eks.autoscaler_role_arn
  depends_on = [module.eks]
}

data "aws_secretsmanager_secret_version" "database" {
  count = var.deploy_platform ? 1 : 0
  secret_id = module.rds.master_secret_arn
}
resource "random_password" "django" {
  length = 48
  special = true
}
resource "kubernetes_namespace_v1" "django" {
  count = var.deploy_platform ? 1 : 0
  metadata { name = "django" }
  depends_on = [module.eks]
}
resource "kubernetes_secret_v1" "django" {
  count = var.deploy_platform ? 1 : 0
  metadata {
    name = "django-secret"
    namespace = kubernetes_namespace_v1.django[0].metadata[0].name
  }
  data = {
    DB_HOST = module.rds.endpoint
    DB_PORT = "5432"
    DB_NAME = module.rds.database_name
    DB_USER = jsondecode(data.aws_secretsmanager_secret_version.database[0].secret_string)["username"]
    DB_PASSWORD = jsondecode(data.aws_secretsmanager_secret_version.database[0].secret_string)["password"]
    DJANGO_SECRET_KEY = random_password.django.result
  }
  type = "Opaque"
}
