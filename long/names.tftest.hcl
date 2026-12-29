mock_provider "azurerm" {}

variables {
  env             = "dev"
  subscription_id = "00000000-0000-0000-0000-000000000000"
}

run "dev" {
  command = plan
  assert {
    condition     = azurerm_storage_blob.after.name == "tfvars/long-after.txt"
    error_message = "The blob has another name."
  }
}
