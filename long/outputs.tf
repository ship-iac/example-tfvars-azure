output "after" {
  description = "The blob written after the wait."
  value       = azurerm_storage_blob.after.name
}
