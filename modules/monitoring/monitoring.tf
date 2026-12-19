resource "helm_release" "metrics_server" {
  name = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart = "metrics-server"
  version = var.metrics_server_chart_version
  namespace = "kube-system"
  timeout = 600
  wait = true
}
resource "helm_release" "monitoring" {
  name = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart = "kube-prometheus-stack"
  version = var.chart_version
  namespace = "monitoring"
  create_namespace = true
  values = [file("${path.module}/values.yaml")]
  timeout = 1200
  wait = true
}
