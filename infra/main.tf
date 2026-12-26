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
resource "azurerm_service_plan" "plan" {
  name                = "ASP-rgcloudresume-82ad"
  resource_group_name = azurerm_resource_group.rg.name
  location            = "UK South"
  os_type             = "Linux"
  sku_name            = "FC1"
}
data "azurerm_storage_account" "deploy" {
  name                = "rgcloudresume921f"
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_function_app_flex_consumption" "app" {
  name                           = "jesse-resume-api"
  resource_group_name            = azurerm_resource_group.rg.name
  location                       = "UK South"
  service_plan_id                = azurerm_service_plan.plan.id
  storage_container_type         = "blobContainer"
  storage_container_endpoint     = "https://rgcloudresume921f.blob.core.windows.net/app-package-jesse-resume-api-1e9aabc"
  storage_authentication_type    = "StorageAccountConnectionString"
  storage_access_key             = data.azurerm_storage_account.deploy.primary_access_key
  runtime_name                   = "python"
  runtime_version                = "3.14"
  maximum_instance_count         = 100
  instance_memory_in_mb          = 2048
  https_only                     = true
  client_certificate_mode        = "Required"
  webdeploy_publish_basic_authentication_enabled = false

  tags = {
    "hidden-link: /app-insights-resource-id" = "/subscriptions/7247f518-bba7-482c-a3cb-c83b22200b95/resourceGroups/rg-cloudresume/providers/microsoft.insights/components/jesse-resume-api"
  }

  site_config {
    ip_restriction_default_action     = "Allow"
    scm_ip_restriction_default_action = "Allow"

    cors {
      allowed_origins     = ["https://jessecloudresume.z33.web.core.windows.net", "https://portal.azure.com"]
      support_credentials = false
    }
  }

  lifecycle {
    ignore_changes = [
      app_settings,
      storage_access_key,
      site_config[0].application_insights_connection_string,
      site_config[0].ip_restriction_default_action,
      site_config[0].scm_ip_restriction_default_action,
    ]
  }
}