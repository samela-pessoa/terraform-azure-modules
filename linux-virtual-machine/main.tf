resource "azurerm_network_interface" "network_interface" {
  for_each = var.linux_virtual_machines

  name                           = each.value.network_interface.name
  resource_group_name            = each.value.resource_group_name
  location                       = each.value.location
  accelerated_networking_enabled = each.value.network_interface.accelerated_networking_enabled
  tags                           = each.value.tags

  ip_configuration {
    name                          = each.value.network_interface.ip_configuration.name
    subnet_id                     = each.value.network_interface.ip_configuration.subnet_id
    private_ip_address_allocation = each.value.network_interface.ip_configuration.private_ip_address_allocation
    private_ip_address            = each.value.network_interface.ip_configuration.private_ip_address
  }
}

resource "azurerm_linux_virtual_machine" "linux_virtual_machine" {
  for_each = var.linux_virtual_machines

  name                  = each.value.name
  resource_group_name   = each.value.resource_group_name
  location              = each.value.location
  size                  = each.value.size
  zone                  = each.value.zone
  custom_data           = each.value.custom_data
  network_interface_ids = [azurerm_network_interface.network_interface[each.key].id]

  admin_username                  = each.value.admin_username
  disable_password_authentication = true
  secure_boot_enabled             = each.value.secure_boot_enabled
  vtpm_enabled                    = each.value.vtpm_enabled

  admin_ssh_key {
    public_key = each.value.admin_ssh_key.public_key
    username   = coalesce(each.value.admin_ssh_key.username, each.value.admin_username)
  }

  os_disk {
    caching              = each.value.os_disk.caching
    storage_account_type = each.value.os_disk.storage_account_type
    disk_size_gb         = each.value.os_disk.disk_size_gb
  }

  source_image_reference {
    publisher = each.value.source_image_reference.publisher
    offer     = each.value.source_image_reference.offer
    sku       = each.value.source_image_reference.sku
    version   = each.value.source_image_reference.version
  }

  dynamic "identity" {
    for_each = each.value.identity != null ? [each.value.identity] : []

    content {
      type         = identity.value.type
      identity_ids = identity.value.identity_ids
    }
  }

  tags = each.value.tags
}
