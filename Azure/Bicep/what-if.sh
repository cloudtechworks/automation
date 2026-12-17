#!/usr/bin/env bash
set -euo pipefail
if [[ $# != 3 || ! $1 =~ ^[[:xdigit:]]{8}(-[[:xdigit:]]{4}){3}-[[:xdigit:]]{12}$ || ! $2 || $2 == -* || $3 != *.bicepparam || ! -f $3 ]]; then
  echo "Usage: $0 SUBSCRIPTION_UUID RESOURCE_GROUP FILE.bicepparam" >&2
  exit 2
fi
command -v jq >/dev/null || { echo 'Install jq first' >&2; exit 2; }
file=$(cd "$(dirname "$3")" && pwd)/$(basename "$3")
az bicep build-params --file "$file" --stdout >/dev/null
az deployment group what-if --subscription "$1" --resource-group "$2" \
  --parameters "$file" --result-format ResourceIdOnly --output json |
  jq -er '
    if .error or (.changes | type) != "array" then error("Unexpected what-if response")
    elif .changes == [] then "No changes reported"
    else [.changes[].changeType] | sort | group_by(.)[] |
      if (.[0] | IN("Create","Delete","Deploy","Ignore","Modify","NoChange","Unsupported"))
      then "\(.[0])\t\(length)" else error("Unknown change type") end
    end'
