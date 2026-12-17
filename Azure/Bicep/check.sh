#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
for file in ./*.bicep ./*.example.bicepparam; do
  echo "Checking $file"
  action=build
  [[ $file == *.bicepparam ]] && action=build-params
  az bicep "$action" --file "$file" --stdout >/dev/null
done
