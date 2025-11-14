# Production Environment Configuration

project_name = "lidlretail"
environment  = "prod"
location     = "westeurope"

# Production-grade settings
acr_sku          = "Premium"
app_service_sku  = "P2v3"

# SignalR configuration
signalr_sku      = "Standard_S1"
signalr_capacity = 2

# Cosmos DB configuration
cosmos_consistency_level  = "Session"
cosmos_throughput        = 1000
cosmos_secondary_location = "northeurope"

# Additional tags
tags = {
  CostCenter       = "Production"
  Owner            = "DevOps-Team"
  Purpose          = "Production"
  BusinessCritical = "Yes"
  DataClass        = "Confidential"
}
