locals {
  container = "/subscriptions/${var.subscription_id}/resourceGroups/shipmate-example/providers/Microsoft.Storage/storageAccounts/shipmateexample0f8e239a/blobServices/default/containers/${var.env}"
}

resource "azurerm_storage_blob" "before" {
  storage_container_id = local.container
  name                 = "tfvars/long-before.txt"
  type                 = "Block"
  source_content       = "written before the wait"
}

resource "terraform_data" "wait" {
  input = azurerm_storage_blob.before.id
  provisioner "local-exec" {
    command = "sleep 3900"
  }
}

resource "azurerm_storage_blob" "after" {
  storage_container_id = local.container
  name                 = "tfvars/long-after.txt"
  type                 = "Block"
  source_content       = "written after ${terraform_data.wait.id}"
}
