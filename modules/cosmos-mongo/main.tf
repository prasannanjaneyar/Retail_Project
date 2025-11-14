resource "azurerm_cosmosdb_account" "main" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  offer_type          = var.offer_type
  kind                = var.kind
  
  enable_automatic_failover     = var.enable_automatic_failover
  enable_multiple_write_locations = var.enable_multiple_write_locations
  
  capabilities {
    name = "EnableMongo"
  }
  
  capabilities {
    name = "mongoEnableDocLevelTTL"
  }
  
  consistency_policy {
    consistency_level       = var.consistency_policy.consistency_level
    max_interval_in_seconds = var.consistency_policy.max_interval_in_seconds
    max_staleness_prefix    = var.consistency_policy.max_staleness_prefix
  }
  
  dynamic "geo_location" {
    for_each = var.geo_locations
    content {
      location          = geo_location.value.location
      failover_priority = geo_location.value.failover_priority
      zone_redundant    = geo_location.value.zone_redundant
    }
  }
  
  mongo_server_version = var.mongo_server_version
  
  public_network_access_enabled = var.public_network_access_enabled
  
  backup {
    type                = var.backup_type
    interval_in_minutes = var.backup_interval_in_minutes
    retention_in_hours  = var.backup_retention_in_hours
    storage_redundancy  = var.backup_storage_redundancy
  }
  
  tags = var.tags
}

# MongoDB Databases
resource "azurerm_cosmosdb_mongo_database" "main" {
  for_each = { for db in var.databases : db.name => db }
  
  name                = each.value.name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.main.name
  
  throughput = lookup(each.value, "throughput", null)
  
  dynamic "autoscale_settings" {
    for_each = lookup(each.value, "autoscale_max_throughput", null) != null ? [1] : []
    content {
      max_throughput = each.value.autoscale_max_throughput
    }
  }
}

# MongoDB Collections
resource "azurerm_cosmosdb_mongo_collection" "main" {
  for_each = { for col in var.collections : "${col.database_name}-${col.name}" => col }
  
  name                = each.value.name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.main.name
  database_name       = azurerm_cosmosdb_mongo_database.main[each.value.database_name].name
  
  shard_key = lookup(each.value, "shard_key", null)
  throughput = lookup(each.value, "throughput", null)
  
  default_ttl_seconds = lookup(each.value, "default_ttl_seconds", null)
  
  dynamic "autoscale_settings" {
    for_each = lookup(each.value, "autoscale_max_throughput", null) != null ? [1] : []
    content {
      max_throughput = each.value.autoscale_max_throughput
    }
  }
  
  dynamic "index" {
    for_each = lookup(each.value, "indexes", [])
    content {
      keys   = index.value.keys
      unique = lookup(index.value, "unique", false)
    }
  }
  
  depends_on = [azurerm_cosmosdb_mongo_database.main]
}
