output "id" {
  description = "Cosmos DB account resource ID"
  value       = azurerm_cosmosdb_account.main.id
}

output "name" {
  description = "Cosmos DB account name"
  value       = azurerm_cosmosdb_account.main.name
}

output "endpoint" {
  description = "Cosmos DB endpoint"
  value       = azurerm_cosmosdb_account.main.endpoint
}

output "primary_key" {
  description = "Primary master key"
  value       = azurerm_cosmosdb_account.main.primary_key
  sensitive   = true
}

output "secondary_key" {
  description = "Secondary master key"
  value       = azurerm_cosmosdb_account.main.secondary_key
  sensitive   = true
}

output "primary_readonly_key" {
  description = "Primary readonly master key"
  value       = azurerm_cosmosdb_account.main.primary_readonly_key
  sensitive   = true
}

output "secondary_readonly_key" {
  description = "Secondary readonly master key"
  value       = azurerm_cosmosdb_account.main.secondary_readonly_key
  sensitive   = true
}

output "connection_string" {
  description = "MongoDB connection string"
  value       = azurerm_cosmosdb_account.main.primary_mongodb_connection_string
  sensitive   = true
}

output "primary_mongodb_connection_string" {
  description = "Primary MongoDB connection string"
  value       = azurerm_cosmosdb_account.main.primary_mongodb_connection_string
  sensitive   = true
}

output "secondary_mongodb_connection_string" {
  description = "Secondary MongoDB connection string"
  value       = azurerm_cosmosdb_account.main.secondary_mongodb_connection_string
  sensitive   = true
}

output "database_ids" {
  description = "Map of database names to IDs"
  value       = { for db in azurerm_cosmosdb_mongo_database.main : db.name => db.id }
}

output "collection_ids" {
  description = "Map of collection names to IDs"
  value       = { for col in azurerm_cosmosdb_mongo_collection.main : col.name => col.id }
}
