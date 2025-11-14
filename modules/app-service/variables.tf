variable "name" {
  description = "Name of the App Service"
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

variable "service_plan_id" {
  description = "ID of the App Service Plan"
  type        = string
}

variable "https_only" {
  description = "Force HTTPS only"
  type        = bool
  default     = true
}

variable "app_settings" {
  description = "App settings (environment variables)"
  type        = map(string)
  default     = {}
}

variable "site_config" {
  description = "Site configuration"
  type        = any
  default     = {}
}

variable "identity_type" {
  description = "Managed identity type (SystemAssigned, UserAssigned, or null)"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
