# IDs
output "linux_virtual_machine_ids" {
  description = "IDs das VMs, por chave."
  value       = { for k, v in azurerm_linux_virtual_machine.linux_virtual_machine : k => v.id }
}

# Rede
output "private_ip_addresses" {
  description = "IP privado de cada VM."
  value       = { for k, v in azurerm_linux_virtual_machine.linux_virtual_machine : k => v.private_ip_address }
}
