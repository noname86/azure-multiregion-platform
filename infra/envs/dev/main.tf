locals {
  regions = {
    uks = {
      location      = "uksouth"
      address_space = "10.10.0.0/16"
      node_vm_size  = "Standard_D2ns_v6"

    }
    sdc = {
      location      = "swedencentral"
      address_space = "10.20.0.0/16"
      node_vm_size  = "Standard_D2s_v6"
    }
  }

  tags = {
    project     = "azure-multiregion-platform"
    environment = "dev"
    managed_by  = "terraform"
  }

  # Entra ID object IDs with cluster admin rights (not secrets)
  aks_admin_object_ids = ["82197347-13a7-48e4-876b-8374ab0782af"]
}

resource "azurerm_resource_group" "region" {
  for_each = local.regions

  name     = "rg-platform-dev-${each.key}"
  location = each.value.location
  tags     = local.tags
}

module "network" {
  source   = "../../modules/network"
  for_each = local.regions

  name                = each.key
  location            = each.value.location
  resource_group_name = azurerm_resource_group.region[each.key].name
  address_space       = each.value.address_space
  tags                = local.tags
}

module "aks" {
  source   = "../../modules/aks"
  for_each = var.aks_enabled ? local.regions : {}

  name                = each.key
  location            = each.value.location
  resource_group_name = azurerm_resource_group.region[each.key].name
  vnet_id             = module.network[each.key].vnet_id
  node_vm_size        = each.value.node_vm_size
  subnet_id           = module.network[each.key].subnet_ids.aks
  admin_object_ids    = local.aks_admin_object_ids
  tags                = local.tags
}

# Global resources (Front Door) live in their own resource group
resource "azurerm_resource_group" "global" {
  name     = "rg-platform-dev-global"
  location = "uksouth"
  tags     = local.tags
}

# Created by AKS from the Gateway annotations, not by Terraform:
# looked up by name in each cluster's node resource group.
data "azurerm_private_link_service" "gateway" {
  for_each = var.frontdoor_enabled ? local.regions : {}

  name                = "pls-gateway"
  resource_group_name = module.aks[each.key].node_resource_group
}

data "azurerm_lb" "gateway" {
  for_each = var.frontdoor_enabled ? local.regions : {}

  name                = "kubernetes-internal"
  resource_group_name = module.aks[each.key].node_resource_group
}

module "frontdoor" {
  source = "../../modules/frontdoor"
  count  = var.frontdoor_enabled ? 1 : 0

  name                = "platform-dev"
  resource_group_name = azurerm_resource_group.global.name
  tags                = local.tags

  origins = {
    for k, v in local.regions : k => {
      location                = v.location
      host_name               = data.azurerm_lb.gateway[k].frontend_ip_configuration[0].private_ip_address
      private_link_service_id = data.azurerm_private_link_service.gateway[k].id
    }
  }
}