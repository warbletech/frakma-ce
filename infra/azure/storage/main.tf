# Bootstrap storage for OpenTofu remote state
# Run ONCE manually before `tofu init`:
#   az group create --name warble-oss-tfstate-rg --location eastus
#   az storage account create --name warbleosstate --resource-group warble-oss-tfstate-rg --sku Standard_LRS
#   az storage container create --name tfstate --account-name warbleosstate

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.100"
    }
  }
}

variable "subscription_id" {
  description = "Azure subscription ID. Set via TF_VAR_subscription_id; do not commit a real value."
  type        = string
}

provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

resource "azurerm_resource_group" "tfstate" {
  name     = "warble-oss-tfstate-rg"
  location = "eastus"
}

resource "azurerm_storage_account" "tfstate" {
  name                     = "warbleosstate"
  resource_group_name      = azurerm_resource_group.tfstate.name
  location                 = azurerm_resource_group.tfstate.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  tags = {
    project    = "warble-oss"
    managed-by = "opentofu"
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}

# MLflow artifact store
resource "azurerm_storage_container" "mlflow" {
  name                  = "mlflow-artifacts"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}

# Airflow logs
resource "azurerm_storage_container" "airflow_logs" {
  name                  = "airflow-logs"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}

output "storage_account_name" {
  value = azurerm_storage_account.tfstate.name
}

output "storage_account_key" {
  value     = azurerm_storage_account.tfstate.primary_access_key
  sensitive = true
}
