# Reusable Azure modules

Call these from a Terraform root under Azure/Terraform, using a configured AzureRM 3.x provider. The example assumes you supply the listed input variables in the root. Keep the endpoint location aligned with the subnet region.

```hcl
module "app_identity" {
  source              = "../modules/managed-identity"
  name                = "id-app"
  location            = var.location
  resource_group_name = var.resource_group_name
}

module "sql_endpoint" {
  source              = "../modules/sql-private-endpoint"
  name                = "pe-app-sql"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.endpoint_subnet_id
  server_id           = var.sql_server_id
  private_dns_zone_id = var.sql_zone_id
}
```

- **Managed identity** returns id, client_id and principal_id. Attach the identity to the workload and grant database permissions separately.
- **SQL private endpoint** takes the logical server ID from the Bicep serverId output and an existing privatelink.database.windows.net zone linked to the client network. It requests automatic approval and returns id and private_ip. Confirm the connection is approved and the server hostname resolves to that address. Use a separate subnet from SQL Managed Instance.

Both modules accept an optional tags map. Run checks/terraform.sh from the repository root to validate the modules independently. The checker preserves sibling module paths inside each cloud’s Terraform directory.
