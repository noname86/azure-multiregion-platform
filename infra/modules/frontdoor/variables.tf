variable "name" {
  description = "Name suffix for Front Door resources, e.g. platform-dev"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the global Front Door resources"
  type        = string
}

variable "origins" {
  description = "AKS gateways reached through Private Link, keyed by region code"
  type = map(object({
    location                = string
    host_name               = string
    private_link_service_id = string
  }))
}

variable "health_probe_interval" {
  description = "Seconds between health probes from each Front Door POP"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}