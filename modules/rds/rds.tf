resource "aws_db_instance" "postgres" {
  count = var.database_type == "rds" ? 1 : 0
  identifier = "${var.name}-postgres"
  engine = "postgres"
  instance_class = var.instance_class
  allocated_storage = 20
  max_allocated_storage = 40
  storage_type = "gp3"
  storage_encrypted = true
  db_name = local.db_name
  username = "django_admin"
  manage_master_user_password = true
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible = false
  multi_az = false
  backup_retention_period = 1
  auto_minor_version_upgrade = true
  deletion_protection = false
  skip_final_snapshot = true
}
