resource "kubernetes_namespace_v1" "jenkins" {
  metadata { name = "jenkins" }
}
resource "kubernetes_storage_class_v1" "jenkins" {
  metadata { name = "jenkins-gp3" }
  storage_provisioner = "ebs.csi.aws.com"
  reclaim_policy = "Delete"
  volume_binding_mode = "WaitForFirstConsumer"
  allow_volume_expansion = true
  parameters = { type = "gp3", encrypted = "true" }
}
resource "kubernetes_service_account_v1" "agent" {
  metadata {
    name = "jenkins-agent"
    namespace = kubernetes_namespace_v1.jenkins.metadata[0].name
    annotations = { "eks.amazonaws.com/role-arn" = var.agent_role_arn }
  }
}
resource "helm_release" "jenkins" {
  name = "jenkins"
  repository = "https://charts.jenkins.io"
  chart = "jenkins"
  version = var.chart_version
  namespace = kubernetes_namespace_v1.jenkins.metadata[0].name
  values = [file("${path.module}/values.yaml")]
  timeout = 1200
  wait = true
  depends_on = [kubernetes_storage_class_v1.jenkins, kubernetes_service_account_v1.agent]
}
