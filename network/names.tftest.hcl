# Plans both environments against a mocked provider, so it needs no Azure login.
mock_provider "azurerm" {}

variables {
  subscription_id = "00000000-0000-0000-0000-000000000000"
}

run "dev" {
  command = plan
  variables {
    env = "dev"
  }
  assert {
    condition     = azurerm_storage_blob.network.name == "tfvars/network.txt"
    error_message = "The blob has another name."
  }
  assert {
    condition     = nonsensitive(azurerm_storage_blob.network.storage_container_id) == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/shipmate-example/providers/Microsoft.Storage/storageAccounts/shipmateexample0f8e239a/blobServices/default/containers/dev"
    error_message = "The blob is in another container."
  }
}

run "prod" {
  command = plan
  variables {
    env = "prod"
  }
  assert {
    condition     = azurerm_storage_blob.network.name == "tfvars/network.txt"
    error_message = "The blob has another name."
  }
  assert {
    condition     = nonsensitive(azurerm_storage_blob.network.storage_container_id) == "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/shipmate-example/providers/Microsoft.Storage/storageAccounts/shipmateexample0f8e239a/blobServices/default/containers/prod"
    error_message = "The blob is in another container."
  }
}
