#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${AWS_REGION:=eu-central-1}"
: "${PROJECT_NAME:=goit-devops-final}"
aws sts get-caller-identity >/dev/null
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply -var="aws_region=$AWS_REGION" -var="project_name=$PROJECT_NAME"
bucket=$(terraform -chdir=bootstrap output -raw bucket_name)
table=$(terraform -chdir=bootstrap output -raw lock_table_name)
cat > backend.hcl <<CONFIG
bucket = "$bucket"
key = "devops-final/terraform.tfstate"
region = "$AWS_REGION"
dynamodb_table = "$table"
encrypt = true
CONFIG
terraform init -backend-config=backend.hcl
echo "Remote state configured. Create terraform.tfvars from the example before deploying."
