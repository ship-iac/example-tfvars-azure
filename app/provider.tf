# TERRAMATE: GENERATED AUTOMATICALLY DO NOT EDIT

language {
  compatible_with {
    opentofu = ">= 1.13"
  }
}
terraform {
  required_version = ">= 1.13"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
  }
}
provider "azurerm" {
  storage_use_azuread = true
  features {
  }
}
