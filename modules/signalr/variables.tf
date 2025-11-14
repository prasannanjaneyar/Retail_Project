variable "name" {
  description = "Name of the SignalR Service"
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

variable "sku" {
  description = "SKU name (Free_F1, Standard_S1)"
  type        = string
  default     = "Free_F1"
}

variable "capacity" {
  description = "Capacity (units)"
  type        = number
  default     = 1
}

variable "service_mode" {
  description = "Service mode (Default, Serverless, Classic)"
  type        = string
  default     = "Default"
}

variable "cors_allowed_origins" {
  description = "List of allowed origins for CORS"
  type        = list(string)
  default     = ["*"]
}

variable "public_network_access_enabled" {
  description = "Enable public network access"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
