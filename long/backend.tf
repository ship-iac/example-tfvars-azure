# TERRAMATE: GENERATED AUTOMATICALLY DO NOT EDIT

terraform {
  backend "azurerm" {
    container_name       = "${var.env}-state"
    key                  = "tfvars/long.tfstate"
    storage_account_name = "shipmateexample0f8e239a"
  }
}
