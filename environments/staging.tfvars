# Staging Environment Configuration

project_name = "lidlretail"
environment  = "staging"
location     = "westeurope"

# Mid-tier settings for staging
acr_sku          = "Standard"
app_service_sku  = "P1v2"

# SignalR configuration
signalr_sku      = "Standard_S1"
signalr_capacity = 1

# Cosmos DB configuration
cosmos_consistency_level  = "Session"
cosmos_throughput        = 400
cosmos_secondary_location = "northeurope"

# Additional tags
tags = {
  CostCenter = "Engineering"
  Owner      = "DevOps-Team"
  Purpose    = "Staging"
}
