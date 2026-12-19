#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p evidence
{
  date -u
  echo "===== EKS nodes ====="
  kubectl get nodes -o wide
  for ns in jenkins argocd monitoring django; do
    echo "===== Namespace: $ns ====="
    kubectl get all -n "$ns"
  done
  echo "===== Argo CD application ====="
  kubectl -n argocd get applications.argoproj.io
  echo "===== Metrics API ====="
  kubectl top nodes
  kubectl -n django top pods
  echo "===== HPA ====="
  kubectl -n django get hpa
  echo "===== ServiceMonitor ====="
  kubectl -n django get servicemonitor
  echo "===== ECR images ====="
  repo="$(terraform output -raw ecr_repository_url)"
  aws ecr describe-images --region "$(terraform output -raw region)" --repository-name "${repo#*/}" --query 'imageDetails[].{tags:imageTags,pushed:imagePushedAt}' --output table
} | tee evidence/verification.txt
echo "Check HTTP endpoints via port-forward; see README."
