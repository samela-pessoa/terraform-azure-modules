variable "virtual_networks" {
  type = map(object({

    # Campos básicos
    name                = string
    resource_group_name = string
    location            = string
    address_space       = list(string)
    dns_servers         = optional(list(string))

    # Subnets
    subnets = map(object({
      name                            = string
      address_prefixes                = list(string)
      service_endpoints               = optional(list(string))
      default_outbound_access_enabled = optional(bool, true)

      # NSG da subnet
      network_security_group = optional(object({
        name = string
        security_rule = optional(map(object({
          name                       = string
          priority                   = number
          direction                  = string
          access                     = string
          protocol                   = string
          source_port_range          = optional(string, "*")
          destination_port_range     = string
          source_address_prefix      = string
          destination_address_prefix = optional(string, "*")
        })), {})
      }))
    }))

    # Tags
    tags = optional(map(string), {})
  }))
}
