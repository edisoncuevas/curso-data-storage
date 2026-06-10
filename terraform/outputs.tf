output "resource_group_name" {
  description = "Nombre del resource group creado"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID del resource group"
  value       = azurerm_resource_group.main.id
}

output "storage_account_name" {
  description = "Nombre de la storage account"
  value       = azurerm_storage_account.main.name
}

output "storage_account_id" {
  description = "ID de la storage account"
  value       = azurerm_storage_account.main.id
}

output "storage_primary_blob_endpoint" {
  description = "Endpoint primario de blobs"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}
