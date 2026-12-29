locals {
  cidr = {
    dev  = "10.10.0.0/16"
    prod = "10.20.0.0/16"
  }
  storage_account = "/subscriptions/${var.subscription_id}/resourceGroups/shipmate-example/providers/Microsoft.Storage/storageAccounts/shipmateexample0f8e239a"
}

resource "azurerm_storage_blob" "network" {
  storage_container_id = "${local.storage_account}/blobServices/default/containers/${var.env}"
  name                 = "tfvars/network.txt"
  type                 = "Block"
  source_content       = "cidr = ${local.cidr[var.env]}"
}
