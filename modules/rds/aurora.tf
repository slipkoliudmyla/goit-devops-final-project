resource "aws_rds_cluster" "postgres" {
  count = var.database_type == "aurora" ? 1 : 0
  cluster_identifier = "${var.name}-aurora"
  engine = "aurora-postgresql"
  database_name = local.db_name
  master_username = "django_admin"
  manage_master_user_password = true
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  storage_encrypted = true
  backup_retention_period = 1
  deletion_protection = false
  skip_final_snapshot = true
}
resource "aws_rds_cluster_instance" "postgres" {
  count = var.database_type == "aurora" ? 1 : 0
  identifier = "${var.name}-aurora-1"
  cluster_identifier = aws_rds_cluster.postgres[0].id
  engine = aws_rds_cluster.postgres[0].engine
  instance_class = var.instance_class
  publicly_accessible = false
}
