# Preview a resource group change

These Bash scripts are new, generic replacements. They contain no tenant-specific configuration. Run the examples from the repository root with a recent Azure CLI and Bicep CLI installed. The preview also needs jq, an Azure login and permission to run what-if in the target resource group.

```mermaid
flowchart LR
  A[Templates and examples] --> B[Compile locally]
  B -->|Error| C[Fix file and retry]
  B -->|Pass| D[Choose subscription and group]
  D --> E[Azure what-if]
  E --> F[Counts by change type]
  F --> G[Review details privately]
```

## 1. Check the examples

```bash
./Azure/Bicep/check.sh
```

The check compiles each template and each example ending in .example.bicepparam. It stops on the first error and discards generated JSON. Warnings remain visible. The ExpressRoute circuit JSONC sample is outside this check. Compilation cannot confirm that referenced networks exist.

## 2. Preview the managed identity

Sign in with `az login` if needed. Use an existing sandbox group. Check the subscription ID against your intended account before continuing.

```bash
az account list --query '[].{Name:name,ID:id}' -o table
read -r -p 'Subscription UUID: ' sub
read -r -p 'Sandbox resource group: ' rg
./Azure/Bicep/what-if.sh "$sub" "$rg" Azure/Bicep/managedIdentity.example.bicepparam
```

The parameter file selects the template through its using directive. For networking examples, copy the example beside its template with a .local.bicepparam suffix and replace all placeholder references. Keep secrets out of files and command history.

The script sends the template and parameters to Azure for a preview. It never deploys. Standard output contains counts only. **Errors and warnings on stderr may include paths or Azure identifiers.** Review logs before sharing.

| Example output | How to read it |
| --- | --- |
| Deploy 1 | One resource is in scope. ResourceIdOnly can group creates and updates under Deploy. |
| Ignore 3 | Three resources are outside the proposed changes. |
| Delete 1 | Stop and investigate the target and template before proceeding. |

For a private property-level review, run the following in the same shell. The output may contain sensitive values.

```bash
az deployment group what-if --subscription "$sub" --resource-group "$rg" \
  --parameters Azure/Bicep/managedIdentity.example.bicepparam --result-format FullResourcePayloads
```

A successful exit means the preview completed. It does not imply approval or zero changes.
