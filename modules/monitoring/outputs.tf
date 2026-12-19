output "grafana_url" { value = "http://localhost:3000" }
output "grafana_password_command" {
  value = "kubectl -n monitoring get secret grafana -o jsonpath='{.data.admin-password}' | base64 -d"
}
