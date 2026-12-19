terraform {
  required_version = ">= 1.8.0, < 2.0.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.100" }
  }
}
variable "aws_region" {
  type = string
  default = "eu-central-1"
}
variable "project_name" {
  type = string
  default = "goit-devops-final"
}
provider "aws" { region = var.aws_region }
module "s3_backend" {
  source = "../modules/s3-backend"
  name = var.project_name
}
output "bucket_name" { value = module.s3_backend.bucket_name }
output "lock_table_name" { value = module.s3_backend.lock_table_name }
output "region" { value = var.aws_region }
