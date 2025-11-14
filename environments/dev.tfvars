# Development Environment Configuration

project_name = "lidlretail"
environment  = "dev"
location     = "westeurope"

# Cost-optimized settings for development
acr_sku          = "Basic"
app_service_sku  = "B1"

# SignalR configuration
signalr_sku      = "Free_F1"
signalr_capacity = 1

# Cosmos DB configuration
cosmos_consistency_level  = "Session"
cosmos_throughput        = 400
cosmos_secondary_location = "northeurope"

# Additional tags
tags = {
  CostCenter = "Engineering"
  Owner      = "DevOps-Team"
  Purpose    = "Development"
}
