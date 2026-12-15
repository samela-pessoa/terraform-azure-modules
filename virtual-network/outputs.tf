# IDs
output "virtual_network_ids" {
  description = "IDs das redes, por chave."
  value       = { for k, v in azurerm_virtual_network.virtual_network : k => v.id }
}

output "subnet_ids" {
  description = "IDs das subnets, com a chave \"rede.subnet\"."
  value       = { for k, v in azurerm_subnet.subnet : k => v.id }
}

output "network_security_group_ids" {
  description = "IDs dos NSGs, com a chave \"rede.subnet\"."
  value       = { for k, v in azurerm_network_security_group.network_security_group : k => v.id }
}
