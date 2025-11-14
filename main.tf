terraform {
  required_version = ">= 1.6.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
}

# Random suffix for globally unique resources
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Local variables
locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Repository  = "retailterraform"
    }
  )
  
  resource_suffix = "${var.environment}-${random_string.suffix.result}"
}

# Resource Group
module "resource_group" {
  source = "./modules/resource-group"
  
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# Azure Container Registry
module "acr" {
  source = "./modules/acr"
  
  name                = "acr${var.project_name}${local.resource_suffix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  sku                 = var.acr_sku
  
  admin_enabled = true
  
  tags = local.common_tags
}

# Azure SignalR Service
module "signalr" {
  source = "./modules/signalr"
  
  name                = "signalr-${var.project_name}${local.resource_suffix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  sku                 = var.signalr_sku
  capacity            = var.signalr_capacity
  
  service_mode = "Default"
  
  cors_allowed_origins = var.environment == "dev" ? [
    "*",
    "http://localhost:3000"
  ] : ["*"]
  
  tags = local.common_tags
}

# Cosmos DB with MongoDB API
module "cosmos_db" {
  source = "./modules/cosmos-mongo"
  
  name                = "cosmos-${var.project_name}-${local.resource_suffix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  
  offer_type                    = "Standard"
  kind                          = "MongoDB"
  mongo_server_version          = "4.2"
  enable_automatic_failover     = var.environment == "prod" ? true : false
  enable_multiple_write_locations = var.environment == "prod" ? true : false
  
  consistency_policy = {
    consistency_level       = var.cosmos_consistency_level
    max_interval_in_seconds = 5
    max_staleness_prefix    = 100
  }
  
  geo_locations = var.environment == "prod" ? [
    {
      location          = var.location
      failover_priority = 0
      zone_redundant    = true
    },
    {
      location          = var.cosmos_secondary_location
      failover_priority = 1
      zone_redundant    = false
    }
  ] : [
    {
      location          = var.location
      failover_priority = 0
      zone_redundant    = false
    }
  ]
  
  databases = [
    {
      name       = "lidl-retail-db"
      throughput = var.cosmos_throughput
    }
  ]
  
  collections = [
    {
      database_name = "lidl-retail-db"
      name          = "products"
      shard_key     = "categoryId"
      throughput    = 400
      indexes = [
        {
          keys   = ["_id"]
          unique = true
        },
        {
          keys   = ["sku"]
          unique = true
        }
      ]
    },
    {
      database_name = "lidl-retail-db"
      name          = "orders"
      shard_key     = "storeId"
      throughput    = 400
      indexes = [
        {
          keys   = ["_id"]
          unique = true
        },
        {
          keys   = ["orderId"]
          unique = true
        }
      ]
    },
    {
      database_name = "lidl-retail-db"
      name          = "inventory"
      shard_key     = "storeId"
      throughput    = 400
    }
  ]
  
  tags = local.common_tags
}

# Backend App Service Plan
resource "azurerm_service_plan" "backend" {
  name                = "asp-backend-${var.project_name}-${var.environment}"
  resource_group_name = module.resource_group.name
  location            = var.location
  os_type             = "Linux"
  sku_name            = var.app_service_sku
  
  tags = local.common_tags
}

# Backend App Service
module "backend_app_service" {
  source = "./modules/app-service"
  
  name                = "app-backend-${var.project_name}-${local.resource_suffix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  service_plan_id     = azurerm_service_plan.backend.id
  
  https_only = true
  
  app_settings = {
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
    DOCKER_REGISTRY_SERVER_URL          = "https://${module.acr.login_server}"
    DOCKER_REGISTRY_SERVER_USERNAME     = module.acr.admin_username
    DOCKER_REGISTRY_SERVER_PASSWORD     = module.acr.admin_password
    WEBSITES_PORT                       = "8080"
    
    # Application settings
    ASPNETCORE_ENVIRONMENT = var.environment
    ConnectionStrings__MongoDB = module.cosmos_db.connection_string
    ConnectionStrings__CosmosDb = module.cosmos_db.connection_string
    Azure__SignalR__ConnectionString = module.signalr.connection_string
    ApplicationInsights__ConnectionString = var.app_insights_connection_string
  }
  
  site_config = {
    always_on                         = var.environment == "prod" ? true : false
    container_registry_use_managed_identity = false
    ftps_state                        = "Disabled"
    http2_enabled                     = true
    minimum_tls_version               = "1.2"
    
    application_stack = {
      docker_image_name   = "${module.acr.login_server}/lidl-retail-backend:${var.image_tag}"
      docker_registry_url = "https://${module.acr.login_server}"
    }
    
    cors = {
      allowed_origins = var.environment == "dev" ? [
        "*",
        "http://localhost:3000"
      ] : ["*"]
      support_credentials = true
    }
  }
  
  identity_type = "SystemAssigned"
  
  tags = local.common_tags
}

# Frontend App Service Plan
resource "azurerm_service_plan" "frontend" {
  name                = "asp-frontend-${var.project_name}-${var.environment}"
  resource_group_name = module.resource_group.name
  location            = var.location
  os_type             = "Linux"
  sku_name            = var.app_service_sku
  
  tags = local.common_tags
}

# Frontend App Service
module "frontend_app_service" {
  source = "./modules/app-service"
  
  name                = "app-frontend-${var.project_name}-${local.resource_suffix}"
  resource_group_name = module.resource_group.name
  location            = var.location
  service_plan_id     = azurerm_service_plan.frontend.id
  
  https_only = true
  
  app_settings = {
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
    DOCKER_REGISTRY_SERVER_URL          = "https://${module.acr.login_server}"
    DOCKER_REGISTRY_SERVER_USERNAME     = module.acr.admin_username
    DOCKER_REGISTRY_SERVER_PASSWORD     = module.acr.admin_password
    WEBSITES_PORT                       = "80"
    
    # Frontend environment variables
    REACT_APP_API_URL     = "https://${module.backend_app_service.default_hostname}"
    REACT_APP_SIGNALR_URL = "https://${module.signalr.hostname}"
    REACT_APP_ENVIRONMENT = var.environment
  }
  
  site_config = {
    always_on                         = var.environment == "prod" ? true : false
    container_registry_use_managed_identity = false
    ftps_state                        = "Disabled"
    http2_enabled                     = true
    minimum_tls_version               = "1.2"
    
    application_stack = {
      docker_image_name   = "${module.acr.login_server}/lidl-retail-frontend:${var.image_tag}"
      docker_registry_url = "https://${module.acr.login_server}"
    }
  }
  
  identity_type = "SystemAssigned"
  
  tags = local.common_tags
}

# Grant App Services access to ACR
resource "azurerm_role_assignment" "backend_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.backend_app_service.identity_principal_id
}

resource "azurerm_role_assignment" "frontend_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.frontend_app_service.identity_principal_id
}
