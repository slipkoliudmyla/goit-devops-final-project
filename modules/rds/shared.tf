locals { db_name = "django" }
resource "aws_db_subnet_group" "main" {
  name = "${var.name}-db"
  subnet_ids = var.subnet_ids
}
resource "aws_security_group" "database" {
  name = "${var.name}-database"
  description = "PostgreSQL only from EKS nodes"
  vpc_id = var.vpc_id
  ingress {
    protocol = "tcp"
    from_port = 5432
    to_port = 5432
    security_groups = [var.node_security_group_id]
  }
}
