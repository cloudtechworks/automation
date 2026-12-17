# Define the provider for Azure
provider "azurerm" {
  features {}
}

# This legacy Single Server example requires AzureRM 3.x.
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}
