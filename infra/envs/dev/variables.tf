variable "aks_enabled" {
  description = "Create the AKS clusters. Set to false to tear them down and stop the costs."
  type        = bool
  default     = false
}

variable "frontdoor_enabled" {
  description = "Create Azure Front Door. Requires the AKS clusters and their gateways."
  type        = bool
  default     = false

  validation {
    condition     = !var.frontdoor_enabled || var.aks_enabled
    error_message = "Front Door needs the AKS clusters: set aks_enabled=true as well."
  }
}