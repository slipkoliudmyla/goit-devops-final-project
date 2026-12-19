variable "chart_version" {
  type = string
  default = null
}
variable "metrics_server_chart_version" {
  type = string
  default = null
}
variable "cluster_name" { type = string }
variable "aws_region" { type = string }
variable "cluster_version" { type = string }
variable "autoscaler_role_arn" { type = string }
variable "autoscaler_chart_version" {
  type = string
  default = null
}
