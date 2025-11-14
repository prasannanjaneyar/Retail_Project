output "id" {
  description = "App Service resource ID"
  value       = azurerm_linux_web_app.main.id
}

output "name" {
  description = "App Service name"
  value       = azurerm_linux_web_app.main.name
}

output "default_hostname" {
  description = "Default hostname of the App Service"
  value       = azurerm_linux_web_app.main.default_hostname
}

output "identity_principal_id" {
  description = "Principal ID of the managed identity"
  value       = try(azurerm_linux_web_app.main.identity[0].principal_id, null)
}

output "identity_tenant_id" {
  description = "Tenant ID of the managed identity"
  value       = try(azurerm_linux_web_app.main.identity[0].tenant_id, null)
}

output "outbound_ip_addresses" {
  description = "Outbound IP addresses"
  value       = azurerm_linux_web_app.main.outbound_ip_addresses
}

output "possible_outbound_ip_addresses" {
  description = "Possible outbound IP addresses"
  value       = azurerm_linux_web_app.main.possible_outbound_ip_addresses
}
