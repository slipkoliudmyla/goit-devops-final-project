#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
terraform plan -var='deploy_platform=true' -var='deploy_application=true' -out=application.tfplan
terraform apply application.tfplan
kubectl -n argocd get applications.argoproj.io
echo "Wait for Argo CD Synced / Healthy; kubectl -n django get pods,svc,hpa"
