data "aws_partition" "current" {}
locals { policy_prefix = "arn:${data.aws_partition.current.partition}:iam::aws:policy/" }
resource "aws_iam_role" "cluster" {
  name = "${var.name}-eks-cluster"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "eks.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy_attachment" "cluster" {
  role = aws_iam_role.cluster.name
  policy_arn = "${local.policy_prefix}AmazonEKSClusterPolicy"
}
resource "aws_cloudwatch_log_group" "cluster" {
  name = "/aws/eks/${var.name}/cluster"
  retention_in_days = 7
}
resource "aws_eks_cluster" "main" {
  name = var.name
  role_arn = aws_iam_role.cluster.arn
  version = var.kubernetes_version
  enabled_cluster_log_types = ["api", "audit", "authenticator"]
  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }
  vpc_config {
    subnet_ids = concat(var.private_subnet_ids, var.public_subnet_ids)
    endpoint_private_access = true
    endpoint_public_access = true
    public_access_cidrs = [var.admin_cidr]
  }
  depends_on = [aws_iam_role_policy_attachment.cluster, aws_cloudwatch_log_group.cluster]
}
resource "aws_iam_role" "node" {
  name = "${var.name}-eks-node"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy_attachment" "node" {
  for_each = toset(["AmazonEKSWorkerNodePolicy", "AmazonEKS_CNI_Policy", "AmazonEC2ContainerRegistryReadOnly"])
  role = aws_iam_role.node.name
  policy_arn = "${local.policy_prefix}${each.key}"
}
resource "aws_launch_template" "node" {
  name_prefix = "${var.name}-node-"
  metadata_options {
    http_endpoint = "enabled"
    http_tokens = "required"
    http_put_response_hop_limit = 1
  }
}
resource "aws_eks_node_group" "main" {
  cluster_name = aws_eks_cluster.main.name
  node_group_name = "workers"
  node_role_arn = aws_iam_role.node.arn
  subnet_ids = var.private_subnet_ids
  instance_types = [var.instance_type]
  capacity_type = "ON_DEMAND"
  scaling_config {
    desired_size = var.desired_size
    min_size = 2
    max_size = 5
  }
  lifecycle { ignore_changes = [scaling_config[0].desired_size] }
  update_config { max_unavailable = 1 }
  launch_template {
    id = aws_launch_template.node.id
    version = aws_launch_template.node.latest_version
  }
  depends_on = [aws_iam_role_policy_attachment.node]
}
