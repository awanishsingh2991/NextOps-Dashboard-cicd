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
    key                  = "env.tfstate"
  }
}
provider "azurerm" {
  features {}
}
