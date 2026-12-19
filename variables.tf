variable "aws_region" {
  type = string
  default = "eu-central-1"
}
variable "project_name" {
  type = string
  default = "goit-devops-final"
}
variable "admin_cidr" {
  description = "Trusted public IPv4 CIDR for EKS API access, e.g. your current public IP/32."
  type = string
  validation {
    condition = can(cidrnetmask(var.admin_cidr)) && var.admin_cidr != "0.0.0.0/0"
    error_message = "Use a trusted IPv4 CIDR (ideally /32), not the entire Internet."
  }
}
variable "kubernetes_version" {
  description = "Optional supported EKS version; null uses AWS default."
  type = string
  default = null
}
variable "node_instance_type" {
  type = string
  default = "t3.medium"
}
variable "node_desired_size" {
  type = number
  default = 3
}
variable "deploy_platform" {
  description = "Install Kubernetes services after infrastructure is ready."
  type = bool
  default = false
}
variable "deploy_application" {
  description = "Create Argo CD Application after the first CI build has been pushed to Git."
  type = bool
  default = false
}
variable "git_repo_url" {
  description = "HTTPS GitHub URL, including .git, readable by Argo CD."
  type = string
  default = ""
}
variable "git_branch" {
  type = string
  default = "final-project"
}
variable "database_type" {
  type = string
  default = "rds"
  validation {
    condition = contains(["rds", "aurora"], var.database_type)
    error_message = "Choose rds or aurora."
  }
}
variable "db_instance_class" {
  description = "RDS instance class, or Aurora provisioned instance class."
  type = string
  default = "db.t3.micro"
}
variable "jenkins_chart_version" {
  type = string
  default = null
}
variable "argocd_chart_version" {
  type = string
  default = null
}
variable "monitoring_chart_version" {
  type = string
  default = null
}
variable "metrics_server_chart_version" {
  type = string
  default = null
}

variable "autoscaler_chart_version" {
  type = string
  default = null
}
