output "resource_group_name" {
  description = "Nombre del Resource Group"
  value       = azurerm_resource_group.main.name
}

output "app_service_name" {
  description = "Nombre del App Service"
  value       = azurerm_linux_web_app.main.name
}

output "app_service_url" {
  description = "URL del App Service"
  value       = "https://${azurerm_linux_web_app.main.default_hostname}"
}

output "storage_account_name" {
  description = "Nombre del Storage Account"
  value       = azurerm_storage_account.app_storage.name
}

output "key_vault_name" {
  description = "Nombre del Key Vault"
  value       = azurerm_key_vault.main.name
}