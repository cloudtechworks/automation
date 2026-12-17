# Operational checks

Run from the repository root with Python 3.9+ or Bash. The Python scripts use the standard library. The cloud checks use existing CLI sessions and only request reads. Treat reports as internal because they include resource names and IDs.

```mermaid
flowchart TD
    A{What are you checking?} -->|Infrastructure change| B[Terraform validation or Bicep preview]
    A -->|Pipeline migration| C[Inventory service connections]
    A -->|Recovery| D[Verify repository archives]
    A -->|Cluster incident| E[Check nodes and pods]
    A -->|Governance| F[Audit resource tags]
    E --> G[Match pod node names to pressure warnings]
    D --> H[Restore a sample in isolation]
```

## Terraform

```bash
./checks/terraform.sh
```

Install Terraform and rsync. Review providers and modules before running. For each Terraform root and each module under modules/ or a root’s modules/ directory, the script checks formatting in a temporary copy. If that passes, it initializes with the backend disabled and validates. Initialization needs access to module and provider sources. No plan or apply runs. Fix formatting in a separate reviewed change and rerun to reach validation. The PostgreSQL Single Server folder is a legacy AzureRM 3.x reference. Use Flexible Server for new deployments. For Azure Bicep use the [preview guide](../Azure/Bicep/).

## Azure DevOps service connections

```bash
python3 checks/connections.py https://dev.azure.com/example Platform
```

Use Azure CLI with the azure-devops extension and access to read service endpoints and pipeline permissions. Review the authentication scheme and confirm a responsible team before migration. The project is the one queried and may share endpoints with other projects. A true allPipelines flag warrants review even if the ID list is empty. A null flag means unknown. Authorized IDs show permission, not actual usage. Check pipeline definitions before retiring a connection.

## Repository backups

```bash
python3 checks/backup.py ./20261217_120000-RepoBackup.zip \
  GitHub/Repos/automation.zip Platform/Repos/network.zip --hours 48
```

Use a trusted local copy from the [backup job](../AWS/Lambda/repo-backup/) and preserve its original modification time. A fresh download timestamp can hide a stale backup. Supply every expected repository using the exact project and repository names. The outer .zip is a gzip tar file. The script checks each requested inner ZIP for nonempty content and CRC errors, using temporary disk space for one repository at a time. A passing result cannot confirm the latest commit or a successful restore. Periodically restore a sample and compare it with the source.

## AKS health

```bash
kubectl config get-contexts
python3 checks/aks.py example-context
```

Use a context with cluster-wide list access to nodes and pods. Investigate nodes with missing or unhealthy conditions first. Match each POD line to its node. For unscheduled pods, review scheduling events. Completed pods are skipped. A single snapshot may include normal rollout delays. Repeat after the rollout and use the [memory pressure scripts](../Azure/AKS/) for follow-up.

## Azure resource tags

```bash
python3 checks/tags.py example-subscription Owner Environment CostCenter
```

Use Azure CLI with read access to the subscription. Tag keys are case-insensitive. Empty and whitespace-only values count as missing. Check resource type support and exemptions before correcting findings. The scope covers visible resources returned by az resource list and excludes resource groups.

## Exit codes and offline tests

Zero means the selected checks passed or the inventory completed. One indicates findings or a failed check. Treat any nonzero exit as requiring review and inspect stderr for CLI failures before interpreting results.

```bash
python3 checks/test_checks.py
```

The smoke tests use temporary CLI substitutes and generated archives. They require Bash, jq and rsync and do not need cloud access.
