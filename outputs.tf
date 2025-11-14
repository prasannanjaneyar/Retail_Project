output "resource_group_name" {
  description = "Name of the resource group"
  value       = module.resource_group.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = module.resource_group.location
}

# ACR Outputs
output "acr_login_server" {
  description = "ACR login server URL"
  value       = module.acr.login_server
}

output "acr_admin_username" {
  description = "ACR admin username"
  value       = module.acr.admin_username
  sensitive   = true
}

output "acr_admin_password" {
  description = "ACR admin password"
  value       = module.acr.admin_password
  sensitive   = true
}

# Backend App Service Outputs
output "backend_app_service_name" {
  description = "Name of the backend App Service"
  value       = module.backend_app_service.name
}

output "backend_app_service_url" {
  description = "URL of the backend App Service"
  value       = "https://${module.backend_app_service.default_hostname}"
}

output "backend_app_service_identity" {
  description = "Managed identity principal ID of backend App Service"
  value       = module.backend_app_service.identity_principal_id
}

# Frontend App Service Outputs
output "frontend_app_service_name" {
  description = "Name of the frontend App Service"
  value       = module.frontend_app_service.name
}

output "frontend_app_service_url" {
  description = "URL of the frontend App Service"
  value       = "https://${module.frontend_app_service.default_hostname}"
}

output "frontend_app_service_identity" {
  description = "Managed identity principal ID of frontend App Service"
  value       = module.frontend_app_service.identity_principal_id
}

# SignalR Outputs
output "signalr_hostname" {
  description = "SignalR Service hostname"
  value       = module.signalr.hostname
}

output "signalr_connection_string" {
  description = "SignalR Service connection string"
  value       = module.signalr.connection_string
  sensitive   = true
}

# Cosmos DB Outputs
output "cosmos_db_endpoint" {
  description = "Cosmos DB endpoint"
  value       = module.cosmos_db.endpoint
}

output "cosmos_db_connection_string" {
  description = "Cosmos DB MongoDB connection string"
  value       = module.cosmos_db.connection_string
  sensitive   = true
}

output "cosmos_db_primary_key" {
  description = "Cosmos DB primary key"
  value       = module.cosmos_db.primary_key
  sensitive   = true
}

# Summary Output
output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    environment         = var.environment
    resource_group      = module.resource_group.name
    backend_url         = "https://${module.backend_app_service.default_hostname}"
    frontend_url        = "https://${module.frontend_app_service.default_hostname}"
    acr_login_server    = module.acr.login_server
    signalr_hostname    = module.signalr.hostname
    cosmos_db_endpoint  = module.cosmos_db.endpoint
  }
}
