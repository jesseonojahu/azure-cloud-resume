terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}
resource "azurerm_resource_group" "rg" {
  name     = "rg-cloudresume"
  location = "UK South"
}
resource "azurerm_storage_account" "sa" {
  name                            = "jessecloudresume"
  resource_group_name             = azurerm_resource_group.rg.name
  location                        = "UK South"
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  allow_nested_items_to_be_public = false
}

resource "azurerm_storage_account_static_website" "web" {
  storage_account_id = azurerm_storage_account.sa.id
  index_document     = "index.html"
}