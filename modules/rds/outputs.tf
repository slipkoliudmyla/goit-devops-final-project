output "endpoint" { value = var.database_type == "rds" ? aws_db_instance.postgres[0].address : aws_rds_cluster.postgres[0].endpoint }
output "database_name" { value = local.db_name }
output "master_secret_arn" {
  value = var.database_type == "rds" ? aws_db_instance.postgres[0].master_user_secret[0].secret_arn : aws_rds_cluster.postgres[0].master_user_secret[0].secret_arn
  sensitive = true
}
