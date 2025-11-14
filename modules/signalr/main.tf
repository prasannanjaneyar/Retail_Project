resource "azurerm_signalr_service" "main" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  
  sku {
    name     = var.sku
    capacity = var.capacity
  }
  
  service_mode = var.service_mode
  
  cors {
    allowed_origins = var.cors_allowed_origins
  }
  
  public_network_access_enabled = var.public_network_access_enabled
  
  tags = var.tags
}
