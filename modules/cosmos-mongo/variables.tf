variable "name" {
  description = "Name of the Cosmos DB account"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "offer_type" {
  description = "Offer type (Standard)"
  type        = string
  default     = "Standard"
}

variable "kind" {
  description = "Kind of Cosmos DB (MongoDB, GlobalDocumentDB, etc.)"
  type        = string
  default     = "MongoDB"
}

variable "mongo_server_version" {
  description = "MongoDB server version (3.2, 3.6, 4.0, 4.2)"
  type        = string
  default     = "4.2"
}

variable "enable_automatic_failover" {
  description = "Enable automatic failover"
  type        = bool
  default     = false
}

variable "enable_multiple_write_locations" {
  description = "Enable multiple write locations"
  type        = bool
  default     = false
}

variable "consistency_policy" {
  description = "Consistency policy configuration"
  type = object({
    consistency_level       = string
    max_interval_in_seconds = number
    max_staleness_prefix    = number
  })
  default = {
    consistency_level       = "Session"
    max_interval_in_seconds = 5
    max_staleness_prefix    = 100
  }
}

variable "geo_locations" {
  description = "List of geo locations"
  type = list(object({
    location          = string
    failover_priority = number
    zone_redundant    = bool
  }))
}

variable "public_network_access_enabled" {
  description = "Enable public network access"
  type        = bool
  default     = true
}

variable "backup_type" {
  description = "Backup type (Continuous or Periodic)"
  type        = string
  default     = "Periodic"
}

variable "backup_interval_in_minutes" {
  description = "Backup interval in minutes (for Periodic backup)"
  type        = number
  default     = 240
}

variable "backup_retention_in_hours" {
  description = "Backup retention in hours (for Periodic backup)"
  type        = number
  default     = 8
}

variable "backup_storage_redundancy" {
  description = "Backup storage redundancy (Geo, Local, Zone)"
  type        = string
  default     = "Geo"
}

variable "databases" {
  description = "List of MongoDB databases to create"
  type = list(object({
    name                     = string
    throughput               = optional(number)
    autoscale_max_throughput = optional(number)
  }))
  default = []
}

variable "collections" {
  description = "List of MongoDB collections to create"
  type = list(object({
    database_name            = string
    name                     = string
    shard_key                = optional(string)
    throughput               = optional(number)
    autoscale_max_throughput = optional(number)
    default_ttl_seconds      = optional(number)
    indexes = optional(list(object({
      keys   = list(string)
      unique = optional(bool, false)
    })), [])
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
