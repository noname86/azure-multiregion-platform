variable "name" {
  description = "Key Vault name, globally unique, 3-24 characters."
  type        = string

  validation {
    condition     = length(var.name) >= 3 && length(var.name) <= 24
    error_message = "Key Vault name must be between 3 and 24 characters."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.name))
    error_message = "Key Vault name must only contain letters, numbers, and hyphens."
  }

  validation {
    condition = !strcontains(var.name, "--")
    error_message = "Key Vault name must not contain consecutive hyphens."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "allowed_ip_ranges" {
  description = "Public IP ranges (CIDR) allowed through the Key Vault firewall, such as admin workstations or CI runners."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}

variable "private_endpoint_subnet_id" {
  description = "ID of the subnet where the private endpoint is created."
  type        = string
}

variable "private_dns_zone_id" {
  description = "ID of the private DNS zone privatelink.vaultcore.azure.net."
  type        = string
}