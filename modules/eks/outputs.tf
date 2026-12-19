output "cluster_name" { value = aws_eks_cluster.main.name }
output "endpoint" { value = aws_eks_cluster.main.endpoint }
output "certificate_authority_data" { value = aws_eks_cluster.main.certificate_authority[0].data }
output "cluster_security_group_id" { value = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id }
output "jenkins_role_arn" { value = aws_iam_role.jenkins.arn }
output "cluster_version" { value = aws_eks_cluster.main.version }
output "autoscaler_role_arn" { value = aws_iam_role.autoscaler.arn }
