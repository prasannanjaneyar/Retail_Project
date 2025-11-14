resource "azurerm_linux_web_app" "main" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.service_plan_id
  https_only          = var.https_only
  
  app_settings = var.app_settings
  
  site_config {
    always_on                         = lookup(var.site_config, "always_on", false)
    container_registry_use_managed_identity = lookup(var.site_config, "container_registry_use_managed_identity", false)
    ftps_state                        = lookup(var.site_config, "ftps_state", "Disabled")
    http2_enabled                     = lookup(var.site_config, "http2_enabled", true)
    minimum_tls_version               = lookup(var.site_config, "minimum_tls_version", "1.2")
    
    dynamic "application_stack" {
      for_each = lookup(var.site_config, "application_stack", null) != null ? [var.site_config.application_stack] : []
      content {
        docker_image_name   = lookup(application_stack.value, "docker_image_name", null)
        docker_registry_url = lookup(application_stack.value, "docker_registry_url", null)
      }
    }
    
    dynamic "cors" {
      for_each = lookup(var.site_config, "cors", null) != null ? [var.site_config.cors] : []
      content {
        allowed_origins     = lookup(cors.value, "allowed_origins", [])
        support_credentials = lookup(cors.value, "support_credentials", false)
      }
    }
  }
  
  dynamic "identity" {
    for_each = var.identity_type != null ? [1] : []
    content {
      type = var.identity_type
    }
  }
  
  tags = var.tags
}
