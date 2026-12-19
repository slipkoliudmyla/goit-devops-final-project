variable "name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "node_security_group_id" { type = string }
variable "database_type" { type = string }
variable "instance_class" { type = string }
