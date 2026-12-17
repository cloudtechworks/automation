# Cloud and systems automation

Browse by task. Install only the runtime and cloud tools used by the selected example. Review targets and write operations before running scripts, especially bulk updates and deletes.

```bash
git clone https://github.com/cloudtechworks/automation.git
cd automation
```

| Task | Start here |
| --- | --- |
| Deploy SQL Database or SQL Managed Instance | [Azure SQL guide](Azure/Bicep/#azure-sql-deployment-paths) · [Terraform modules](Azure/Terraform/modules/)
| Compile infrastructure or preview Azure changes | [Bicep walkthrough](Azure/Bicep/) |
| Investigate node memory pressure | [AKS scripts](Azure/AKS/) |
| Review pipeline access and identity migration | [Service connections](Azure/DevOps/ServiceConnections/) |
| Inspect backup jobs and agent setup | [Repository backup](AWS/Lambda/repo-backup/) · [Systems Manager](AWS/SystemsManager/) |
| Compare infrastructure examples | [AWS Terraform](AWS/Terraform/) · [Azure Terraform](Azure/Terraform/) |
| Administer users and systems | [Active Directory](Server/ActiveDirectory/) · [Microsoft 365](O365/) · [SQL](SQL/) |

## Operational checks

See the [runbook](checks/) for prerequisites, example commands and exit codes.

| Check | What to review |
| --- | --- |
| [Terraform](checks/terraform.sh) | Formatting and validation across AWS and Azure roots |
| [Service connections](checks/connections.py) | Authentication schemes and pipeline permissions before migration |
| [Repository backups](checks/backup.py) | Archive age, missing repositories and corrupt ZIPs |
| [AKS health](checks/aks.py) | Node pressure and pods that are waiting or failing |
| [Azure tags](checks/tags.py) | Missing and blank tag values by resource |

## Contributing

Include prerequisites, a runnable example, expected output and any side effects. Use fictional values in examples. Follow PEP 8 for Python and run ShellCheck on Bash scripts.
