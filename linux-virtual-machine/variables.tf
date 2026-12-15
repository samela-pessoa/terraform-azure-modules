variable "linux_virtual_machines" {
  type = map(object({

    # Campos básicos
    name                = string
    resource_group_name = string
    location            = string
    size                = string
    admin_username      = string
    zone                = optional(string)
    custom_data         = optional(string)

    # Segurança
    secure_boot_enabled = optional(bool, true)
    vtpm_enabled        = optional(bool, true)

    # Acesso somente por chave SSH
    admin_ssh_key = object({
      public_key = string
      username   = optional(string) # padrão: admin_username
    })

    # Interface de rede (sem IP público)
    network_interface = object({
      name                           = string
      accelerated_networking_enabled = optional(bool, false)
      ip_configuration = object({
        name                          = optional(string, "internal")
        subnet_id                     = string
        private_ip_address_allocation = optional(string, "Dynamic")
        private_ip_address            = optional(string)
      })
    })

    # Disco do sistema
    os_disk = optional(object({
      caching              = optional(string, "ReadWrite")
      storage_account_type = optional(string, "Premium_LRS")
      disk_size_gb         = optional(number)
    }), {})

    # Imagem
    source_image_reference = optional(object({
      publisher = optional(string, "Canonical")
      offer     = optional(string, "ubuntu-24_04-lts")
      sku       = optional(string, "server")
      version   = optional(string, "latest")
    }), {})

    # Identity
    identity = optional(object({
      type         = string # SystemAssigned | UserAssigned
      identity_ids = optional(list(string))
    }))

    # Tags
    tags = optional(map(string), {})
  }))
}
