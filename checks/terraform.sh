#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
failed=0
for root in AWS/Terraform/* Azure/Terraform/*; do
  [[ -d $root ]] || continue
  echo "Checking $root"
  mkdir "$tmp/work"
  rsync -a --exclude=.terraform --exclude='*.tfstate*' "$root/" "$tmp/work/"
  if ! (cd "$tmp/work" && terraform fmt -check -recursive &&
    terraform init -backend=false -input=false && terraform validate); then
    echo "FAIL $root" >&2
    failed=1
  else
    echo "PASS $root"
  fi
  rm -rf "$tmp/work"
done
exit "$failed"
