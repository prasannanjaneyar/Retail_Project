output "id" {
  description = "SignalR Service resource ID"
  value       = azurerm_signalr_service.main.id
}

output "name" {
  description = "SignalR Service name"
  value       = azurerm_signalr_service.main.name
}

output "hostname" {
  description = "SignalR Service hostname"
  value       = azurerm_signalr_service.main.hostname
}

output "primary_access_key" {
  description = "Primary access key"
  value       = azurerm_signalr_service.main.primary_access_key
  sensitive   = true
}

output "secondary_access_key" {
  description = "Secondary access key"
  value       = azurerm_signalr_service.main.secondary_access_key
  sensitive   = true
}

output "primary_connection_string" {
  description = "Primary connection string"
  value       = azurerm_signalr_service.main.primary_connection_string
  sensitive   = true
}

output "secondary_connection_string" {
  description = "Secondary connection string"
  value       = azurerm_signalr_service.main.secondary_connection_string
  sensitive   = true
}

output "connection_string" {
  description = "Primary connection string (alias)"
  value       = azurerm_signalr_service.main.primary_connection_string
  sensitive   = true
}
