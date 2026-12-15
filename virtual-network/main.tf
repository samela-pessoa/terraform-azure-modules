locals {
  # uma entrada por subnet, com a chave "rede.subnet"
  subnets = merge([
    for vnet_key, vnet in var.virtual_networks : {
      for subnet_key, subnet in vnet.subnets :
      "${vnet_key}.${subnet_key}" => merge(subnet, { vnet_key = vnet_key })
    }
  ]...)

  subnets_com_nsg = { for k, v in local.subnets : k => v if v.network_security_group != null }
}

resource "azurerm_virtual_network" "virtual_network" {
  for_each = var.virtual_networks

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  address_space       = each.value.address_space
  dns_servers         = each.value.dns_servers
  tags                = each.value.tags
}

resource "azurerm_subnet" "subnet" {
  for_each = local.subnets

  name                            = each.value.name
  resource_group_name             = var.virtual_networks[each.value.vnet_key].resource_group_name
  virtual_network_name            = azurerm_virtual_network.virtual_network[each.value.vnet_key].name
  address_prefixes                = each.value.address_prefixes
  service_endpoints               = each.value.service_endpoints
  default_outbound_access_enabled = each.value.default_outbound_access_enabled
}

resource "azurerm_network_security_group" "network_security_group" {
  for_each = local.subnets_com_nsg

  name                = each.value.network_security_group.name
  resource_group_name = var.virtual_networks[each.value.vnet_key].resource_group_name
  location            = var.virtual_networks[each.value.vnet_key].location
  tags                = var.virtual_networks[each.value.vnet_key].tags

  dynamic "security_rule" {
    for_each = each.value.network_security_group.security_rule

    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "subnet_network_security_group_association" {
  for_each = local.subnets_com_nsg

  subnet_id                 = azurerm_subnet.subnet[each.key].id
  network_security_group_id = azurerm_network_security_group.network_security_group[each.key].id
}
