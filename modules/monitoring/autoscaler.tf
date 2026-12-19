resource "helm_release" "cluster_autoscaler" {
  name = "cluster-autoscaler"
  repository = "https://kubernetes.github.io/autoscaler"
  chart = "cluster-autoscaler"
  namespace = "kube-system"
  version = var.autoscaler_chart_version
  values = [yamlencode({
    autoDiscovery = { clusterName = var.cluster_name }
    awsRegion = var.aws_region
    cloudProvider = "aws"
    image = { tag = "v${var.cluster_version}.0" }
    rbac = {
      serviceAccount = {
        create = true
        name = "cluster-autoscaler"
        annotations = { "eks.amazonaws.com/role-arn" = var.autoscaler_role_arn }
      }
    }
    extraArgs = { "skip-nodes-with-local-storage" = "false", "balance-similar-node-groups" = "true" }
  })]
  timeout = 600
  wait = true
}
