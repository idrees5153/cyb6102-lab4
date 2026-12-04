#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

PLAN_DIR=$(mktemp -d)
trap 'rm -rf "$PLAN_DIR"' EXIT

echo "===== Terraform initialization ====="
terraform -chdir=terraform init \
  -input=false \
  -lockfile=readonly

echo "===== Terraform validation ====="
terraform -chdir=terraform validate -no-color

echo "===== OPA policy validation ====="
opa check --strict policies/iac/storage.rego

echo "===== Generate Terraform plan ====="
terraform -chdir=terraform plan \
  -refresh=false \
  -input=false \
  -no-color \
  -out="$PLAN_DIR/check.tfplan"

terraform -chdir=terraform show -json \
  "$PLAN_DIR/check.tfplan" \
  > "$PLAN_DIR/check.json"

echo "===== Evaluate IaC security policy ====="

opa eval \
  --data policies/iac/storage.rego \
  --input "$PLAN_DIR/check.json" \
  --format pretty \
  'data.lab3.deny'

RESULT=$(opa eval \
  --data policies/iac/storage.rego \
  --input "$PLAN_DIR/check.json" \
  --format raw \
  'data.lab3.allow')

if [ "$RESULT" != "true" ]; then
    echo "DENIED: IaC security policy violation"
    exit 1
fi

echo "PASS: IaC security policy approved"
