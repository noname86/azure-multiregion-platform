output "aks_clusters" {
  description = "AKS cluster names and resource groups, keyed by region"
  value = {
    for k, m in module.aks : k => {
      name           = m.name
      resource_group = azurerm_resource_group.region[k].name
    }
  }
}

output "frontdoor_url" {
  description = "Public URL of the Front Door endpoint"
  value       = var.frontdoor_enabled ? "https://${module.frontdoor[0].endpoint_host_name}" : null
}