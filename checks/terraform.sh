#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0
shopt -s nullglob
for root in {AWS,Azure}/Terraform/{*,modules/*,*/modules/*}; do
  files=("$root"/*.tf)
  (( ${#files[@]} )) || continue
  echo "Checking $root"
  tree=${root%%/Terraform/*}/Terraform
  mkdir -p "$tmp/work/$tree"
  rsync -a --exclude=.terraform --exclude='*.tfstate*' "$tree/" "$tmp/work/$tree/"
  if ! (cd "$tmp/work/$root" && terraform fmt -check -recursive &&
    terraform init -backend=false -input=false && terraform validate); then
    echo "FAIL $root" >&2
    failed=1
  else
    echo "PASS $root"
  fi
  rm -rf "$tmp/work"
done
exit "$failed"
