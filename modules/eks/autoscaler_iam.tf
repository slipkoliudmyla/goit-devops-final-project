resource "aws_iam_role" "autoscaler" {
  name = "${var.name}-cluster-autoscaler"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Federated = aws_iam_openid_connect_provider.eks.arn }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = { StringEquals = {
        "${local.oidc_host}:aud" = "sts.amazonaws.com"
        "${local.oidc_host}:sub" = "system:serviceaccount:kube-system:cluster-autoscaler"
      } }
    }]
  })
}
resource "aws_iam_role_policy" "autoscaler" {
  name = "scale-project-nodegroup"
  role = aws_iam_role.autoscaler.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["autoscaling:DescribeAutoScalingGroups", "autoscaling:DescribeAutoScalingInstances", "autoscaling:DescribeLaunchConfigurations", "autoscaling:DescribeScalingActivities", "autoscaling:DescribeTags", "ec2:DescribeImages", "ec2:DescribeInstanceTypes", "ec2:DescribeLaunchTemplateVersions", "ec2:GetInstanceTypesFromInstanceRequirements", "eks:DescribeNodegroup"]
      Resource = "*"
    }, {
      Effect = "Allow"
      Action = ["autoscaling:SetDesiredCapacity", "autoscaling:TerminateInstanceInAutoScalingGroup"]
      Resource = "*"
      Condition = { StringEquals = {
        "aws:ResourceTag/k8s.io/cluster-autoscaler/enabled" = "true"
        "aws:ResourceTag/k8s.io/cluster-autoscaler/${var.name}" = "owned"
      } }
    }]
  })
}
resource "aws_autoscaling_group_tag" "enabled" {
  autoscaling_group_name = aws_eks_node_group.main.resources[0].autoscaling_groups[0].name
  tag {
    key = "k8s.io/cluster-autoscaler/enabled"
    value = "true"
    propagate_at_launch = false
  }
}
resource "aws_autoscaling_group_tag" "cluster" {
  autoscaling_group_name = aws_eks_node_group.main.resources[0].autoscaling_groups[0].name
  tag {
    key = "k8s.io/cluster-autoscaler/${var.name}"
    value = "owned"
    propagate_at_launch = false
  }
}
