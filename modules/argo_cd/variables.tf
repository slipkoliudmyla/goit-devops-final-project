variable "chart_version" {
  type = string
  default = null
}
variable "repo_url" { type = string }
variable "target_revision" { type = string }
variable "create_application" {
  type = bool
  default = false
}
