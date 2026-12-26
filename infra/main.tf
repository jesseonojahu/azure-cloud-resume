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

resource "azurerm_cosmosdb_account" "db" {
  name                       = "jessecloudresume-db1"
  resource_group_name        = azurerm_resource_group.rg.name
  location                   = "UK South"
  offer_type                 = "Standard"
  kind                       = "GlobalDocumentDB"
  automatic_failover_enabled = true

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = "UK South"
    failover_priority = 0
  }

  capabilities {
    name = "EnableServerless"
  }

  tags = {
    defaultExperience       = "Core (SQL)"
    hidden-cosmos-mmspecial = ""
    hidden-workload-type    = "Development/Testing"
  }
}

resource "azurerm_cosmosdb_sql_database" "resume" {
  name                = "resume"
  resource_group_name = azurerm_resource_group.rg.name
  account_name        = azurerm_cosmosdb_account.db.name
}

resource "azurerm_cosmosdb_sql_container" "counter" {
  name                  = "counter"
  resource_group_name   = azurerm_resource_group.rg.name
  account_name          = azurerm_cosmosdb_account.db.name
  database_name         = azurerm_cosmosdb_sql_database.resume.name
  partition_key_paths   = ["/id"]
  partition_key_version = 2

  indexing_policy {
    indexing_mode = "consistent"

    included_path {
      path = "/*"
    }
  }
}