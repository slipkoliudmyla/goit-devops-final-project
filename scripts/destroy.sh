#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Delete GitOps app first while Argo CD and its finalizer controller still exist.
if kubectl -n argocd get application django-app >/dev/null 2>&1; then
  kubectl -n argocd delete application django-app --wait=true --timeout=300s
fi
# Uninstall platform while EKS API and worker nodes still exist.
terraform plan -var='deploy_platform=false' -var='deploy_application=false' -out=remove-platform.tfplan
terraform apply remove-platform.tfplan
# Then delete EKS, RDS, ECR and networking. Remote state remains for safe cleanup.
terraform destroy -var='deploy_platform=false' -var='deploy_application=false'
echo "Main stack removed. Verify AWS resources and charges; bootstrap remains."
