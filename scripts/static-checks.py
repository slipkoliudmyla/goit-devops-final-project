#!/usr/bin/env python3
"""Offline structural checks; not a substitute for terraform validate/helm lint."""
import ast
import pathlib
import re
import subprocess
import sys
import yaml

root = pathlib.Path(__file__).resolve().parent.parent
counts = {}
for path in sorted(root.rglob("*.py")):
    ast.parse(path.read_text(), filename=str(path))
    counts["Python syntax"] = counts.get("Python syntax", 0) + 1
for path in sorted(root.rglob("*.yaml")):
    if "templates" in path.parts:
        continue
    list(yaml.safe_load_all(path.read_text()))
    counts["YAML syntax (non-template)"] = counts.get("YAML syntax (non-template)", 0) + 1
for path in sorted(root.rglob("*.yml")):
    list(yaml.safe_load_all(path.read_text()))
    counts["YAML syntax (non-template)"] = counts.get("YAML syntax (non-template)", 0) + 1
for path in sorted((root / "scripts").glob("*.sh")):
    subprocess.run(["bash", "-n", str(path)], check=True)
    counts["Bash syntax"] = counts.get("Bash syntax", 0) + 1
# HCL delimiter consistency outside strings/comments. This is deliberately
# not a full HCL parser or resource schema validation.
for path in sorted(root.rglob("*.tf")):
    s = re.sub(r'"(?:\\.|[^"\\])*"', '""', path.read_text())
    s = re.sub(r"(?m)//.*$|#.*$", "", s)
    stack = []
    matching = {"}":"{", "]":"[", ")":"("}
    for ch in s:
        if ch in "{[(":
            stack.append(ch)
        elif ch in "}])":
            if not stack or stack.pop() != matching[ch]:
                raise ValueError(f"Unbalanced HCL delimiter in {path}")
    if stack:
        raise ValueError(f"Unclosed HCL delimiter in {path}")
    counts["Terraform delimiter consistency"] = counts.get("Terraform delimiter consistency", 0) + 1
expected = ["s3-backend", "vpc", "ecr", "eks", "rds", "jenkins", "argo_cd", "monitoring"]
assert all((root / "modules" / m).is_dir() for m in expected)
checks = {
    "AWS modules": (root / "main.tf", ['module "vpc"', 'module "eks"', 'module "ecr"', 'module "rds"']),
    "GitOps": (root / "Django" / "Jenkinsfile", ["Django tests", "Build and push immutable image", "Update GitOps deployment"]),
    "HPA": (root / "charts/django-app/templates/hpa.yaml", ["autoscaling/v2", "averageUtilization"]),
    "Monitoring": (root / "charts/django-app/templates/servicemonitor.yaml", ["ServiceMonitor", "/metrics/"]),
}
for label, (path, texts) in checks.items():
    assert all(t in path.read_text() for t in texts), label
print("Offline structural checks completed")
for label, count in counts.items():
    print(f"PASS: {label}: {count} files")
print("PASS: eight modules and required key CI/CD and monitoring references present")
print("NOT RUN: terraform validate, helm lint, Django unit tests, Docker build, AWS apply, live CI/CD and monitoring.")
