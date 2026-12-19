variable "name" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "public_subnet_ids" { type = list(string) }
variable "admin_cidr" { type = string }
variable "kubernetes_version" { type = string }
variable "instance_type" { type = string }
variable "desired_size" { type = number }
variable "ecr_repository_arn" { type = string }
