output "cluster_name" { value = module.eks.cluster_name }
output "region" { value = var.aws_region }
output "ecr_repository_url" { value = module.ecr.repository_url }
output "database_endpoint" { value = module.rds.endpoint }
output "vpc_id" { value = module.vpc.vpc_id }
output "jenkins_url" { value = var.deploy_platform ? "http://localhost:8080" : null }
output "argocd_url" { value = var.deploy_platform ? "https://localhost:8081" : null }
output "grafana_url" { value = var.deploy_platform ? "http://localhost:3000" : null }
output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}
