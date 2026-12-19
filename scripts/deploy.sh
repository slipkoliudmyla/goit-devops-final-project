#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f terraform.tfvars || ! -f backend.hcl ]]; then
  echo "Create terraform.tfvars; run scripts/bootstrap.sh first." >&2
  exit 1
fi
if grep -q '203\.0\.113\.10' terraform.tfvars; then
  echo "Replace the example admin_cidr with your actual trusted public IP/32." >&2
  exit 1
fi
terraform init -backend-config=backend.hcl
terraform validate
# First stage: no Kubernetes provider resources until EKS is active.
terraform plan -var='deploy_platform=false' -var='deploy_application=false' -out=infra.tfplan
terraform apply infra.tfplan
aws eks update-kubeconfig --region "$(terraform output -raw region)" --name "$(terraform output -raw cluster_name)"
kubectl get nodes
# Use this script for a fresh stack only. Subsequent updates: terraform apply -var=deploy_platform=true with the appropriate deploy_application value.
# Second stage: install platform Helm releases and Kubernetes secrets.
terraform plan -var='deploy_platform=true' -var='deploy_application=false' -out=platform.tfplan
terraform apply platform.tfplan
kubectl -n jenkins rollout status statefulset/jenkins --timeout=10m
kubectl -n argocd rollout status deployment/argocd-server --timeout=10m
kubectl get all -n monitoring
echo "Configure Jenkins job, run the first CI build, set git_repo_url, then enable deploy_application."
