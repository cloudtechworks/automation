terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.0, < 4.0"
    }
  }
}

variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}

variable "subnet_id" { type = string }
variable "private_dns_zone_id" { type = string }
variable "server_id" {
  type = string
  validation {
    condition     = can(regex("(?i)/providers/Microsoft[.]Sql/servers/[^/]+$", var.server_id))
    error_message = "Supply the resource ID of a logical SQL server."
  }
}

resource "azurerm_private_endpoint" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  subnet_id           = var.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "${var.name}-sql"
    private_connection_resource_id = var.server_id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "sql"
    private_dns_zone_ids = [var.private_dns_zone_id]
  }
}

output "id" { value = azurerm_private_endpoint.this.id }
output "private_ip" { value = azurerm_private_endpoint.this.private_service_connection[0].private_ip_address }
