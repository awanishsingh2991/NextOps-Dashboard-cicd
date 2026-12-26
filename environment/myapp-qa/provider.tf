terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstateawanish01"
    container_name       = "tfstate"
    key                  = "myapp-qa.tfstate"
  }
  }
provider "azurerm" {
  features {}
}
# reset the backend configuration to use local state for this environment