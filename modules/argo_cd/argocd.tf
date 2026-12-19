resource "helm_release" "argocd" {
  name = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart = "argo-cd"
  version = var.chart_version
  namespace = "argocd"
  create_namespace = true
  values = [file("${path.module}/values.yaml")]
  timeout = 1200
  wait = true
}
resource "helm_release" "applications" {
  count = var.create_application ? 1 : 0
  name = "project-applications"
  chart = "${path.module}/charts"
  namespace = helm_release.argocd.namespace
  values = [yamlencode({
    applications = [{
      name = "django-app"
      repoURL = var.repo_url
      targetRevision = var.target_revision
      path = "charts/django-app"
      namespace = "django"
    }]
  })]
  lifecycle {
    precondition {
      condition = can(regex("^https://github\\.com/[^/]+/[^/]+(\\.git)?$", var.repo_url))
      error_message = "Set git_repo_url to the GitHub repository URL before enabling deploy_application."
    }
  }
  depends_on = [helm_release.argocd]
}
