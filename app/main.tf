locals {
  replicas = {
    dev  = 2
    prod = 3
  }
  storage_account = "/subscriptions/${var.subscription_id}/resourceGroups/shipmate-example/providers/Microsoft.Storage/storageAccounts/shipmateexample0f8e239a"
}

resource "azurerm_storage_blob" "app" {
  storage_container_id = "${local.storage_account}/blobServices/default/containers/${var.env}"
  name                 = "tfvars/app.txt"
  type                 = "Block"
  source_content       = "replicas = ${local.replicas[var.env]}"
}
