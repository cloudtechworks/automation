# Create the resource group
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# Create the PostgreSQL server
resource "azurerm_postgresql_server" "psql" {
  name                         = var.server_name
  location                     = azurerm_resource_group.rg.location
  resource_group_name          = azurerm_resource_group.rg.name
  version                      = "10"
  administrator_login          = var.admin_username
  administrator_login_password = var.admin_password

  sku_name                         = "GP_Gen5_2"
  ssl_enforcement_enabled          = true
  ssl_minimal_tls_version_enforced = "TLS1_2"
  # No public firewall exceptions are created by this example.

}

# Create the PostgreSQL database
resource "azurerm_postgresql_database" "psqldb" {
  charset             = "UTF8"
  collation           = "English_United States.1252"
  name                = var.database_name
  server_name         = azurerm_postgresql_server.psql.name
  resource_group_name = azurerm_postgresql_server.psql.resource_group_name
}
