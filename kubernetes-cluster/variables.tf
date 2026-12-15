variable "kubernetes_clusters" {
  type = map(object({

    # Campos básicos
    name                = string
    resource_group_name = string
    location            = string
    kubernetes_version  = optional(string)
    sku_tier            = optional(string, "Free")

    # DNS e cluster privado
    dns_prefix                          = string
    private_cluster_enabled             = optional(bool, true)
    private_dns_zone_id                 = optional(string)
    private_cluster_public_fqdn_enabled = optional(bool, false)

    # Workload identity
    oidc_issuer_enabled       = optional(bool, true)
    workload_identity_enabled = optional(bool, true)

    # Node pool de sistema
    default_node_pool = object({
      name                 = string
      vm_size              = string
      node_count           = optional(number, 2) # ignorado com autoscaling
      auto_scaling_enabled = optional(bool, false)
      min_count            = optional(number)
      max_count            = optional(number)
      max_pods             = optional(number)
      os_disk_size_gb      = optional(number)
      zones                = optional(list(string))
      vnet_subnet_id       = optional(string)
      type                 = optional(string, "VirtualMachineScaleSets")
      upgrade_settings = optional(object({
        max_surge = optional(string, "10%")
      }), {})
    })

    # Identity
    identity = optional(object({
      type         = optional(string, "SystemAssigned") # SystemAssigned | UserAssigned
      identity_ids = optional(list(string))
    }), {})

    # Acesso à API (cluster público)
    api_server_access_profile = optional(object({
      authorized_ip_ranges = optional(list(string))
    }))

    # RBAC e Microsoft Entra ID
    role_based_access_control_enabled = optional(bool, true)
    azure_active_directory_role_based_access_control = optional(object({
      tenant_id              = optional(string)
      admin_group_object_ids = optional(list(string))
      azure_rbac_enabled     = optional(bool, true)
    }))

    # Rede
    network_profile = optional(object({
      network_plugin      = optional(string, "azure")
      network_plugin_mode = optional(string, "overlay")
      network_policy      = optional(string)
      network_data_plane  = optional(string, "azure")
      service_cidr        = optional(string)
      dns_service_ip      = optional(string)
      pod_cidr            = optional(string)
      ip_versions         = optional(list(string))
      load_balancer_sku   = optional(string, "standard")
      outbound_type       = optional(string, "loadBalancer")
    }), {})

    # Tags
    tags = optional(map(string), {})
  }))
}
