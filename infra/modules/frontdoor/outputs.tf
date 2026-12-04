output "profile_id" {
  description = "ID of the Front Door profile"
  value       = azurerm_cdn_frontdoor_profile.this.id
}

output "endpoint_id" {
  description = "ID of the Front Door endpoint (used by the WAF security policy)"
  value       = azurerm_cdn_frontdoor_endpoint.this.id
}

output "endpoint_host_name" {
  description = "Public host name of the Front Door endpoint"
  value       = azurerm_cdn_frontdoor_endpoint.this.host_name
}