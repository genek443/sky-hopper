terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 3.90" }
  }
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "skyhoppertfstate"
    container_name       = "tfstate"
    key                  = "sky-hopper.tfstate"
  }
}

provider "azurerm" {
  features {}
}
