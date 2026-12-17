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

## Azure SQL deployment paths

```mermaid
flowchart LR
  G[Entra admin group] --> S[Logical SQL server]
  S --> D[Azure SQL Database]
  S --> P[Private endpoint and DNS]
  G --> M[SQL Managed Instance]
  N[Dedicated delegated subnet] --> M
  M --> B[Managed database]
```

Copy each selected example to a matching .local.bicepparam file beside it. Replace the sample names, zero GUIDs and network IDs. The zero admin ID deliberately fails during deployment evaluation. Review the target region, available SKUs, quota and cost before deployment.

### Logical server and database

1. Preview [sql-server](sql-server.example.bicepparam) with an existing Entra administrator group. The default is Entra-only authentication. Public access is disabled. For mixed authentication, supply the secure password through a secret reference.
2. After provisioning the server, use its name in [sql-database](sql-database.example.bicepparam). The wrapper reads the existing server location, so a server preview alone is insufficient. The resources file is an internal module.
3. The example uses serverless compute with a 60-minute auto-pause delay. The database uses zone redundancy and 35 days of short-term retention. Check regional availability. Set autoPauseDelay to -1 when enabling long-term retention.
4. Configure private connectivity using the [Terraform endpoint module](../Terraform/modules/) or existing network infrastructure. Verify DNS resolution from the application network.

### Managed Instance and managed database

Use [sql-managed-instance](sql-managed-instance.example.bicepparam) independently. Supply a dedicated subnet delegated to Microsoft.Sql/managedInstances in the same region and verify its network policies, routes and available addresses. Check Entra directory permissions for the instance identity. The template creates a General Purpose instance with four vCores, 32 GiB storage, license included, a system-assigned identity and one database. The public data endpoint is disabled. This is a billable instance even when the database is idle.

### Preview and deploy one selected file

Use the subscription and resource group selected above. Run the deployment command only after reviewing the preview. Repeat for each file in dependency order.

```bash
params=Azure/Bicep/sql-server.local.bicepparam
./Azure/Bicep/what-if.sh "$sub" "$rg" "$params"
```

```bash
az deployment group create --subscription "$sub" --resource-group "$rg" \
  --parameters "$params" --query properties.outputs
```
