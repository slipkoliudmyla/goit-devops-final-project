output "url" { value = "http://localhost:8080" }
output "admin_password_command" {
  value = "kubectl -n jenkins get secret jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d"
}
