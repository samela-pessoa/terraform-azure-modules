locals {
  # cluster privado com zona DNS própria (nem System, nem None)
  custom_private_dns_zone = {
    for k, v in var.kubernetes_clusters : k =>
    v.private_cluster_enabled && !contains(["System", "None"], coalesce(v.private_dns_zone_id, "System"))
  }
}

resource "azurerm_kubernetes_cluster" "kubernetes_cluster" {
  for_each = var.kubernetes_clusters

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  kubernetes_version  = each.value.kubernetes_version
  sku_tier            = each.value.sku_tier

  dns_prefix                 = local.custom_private_dns_zone[each.key] ? null : each.value.dns_prefix
  dns_prefix_private_cluster = local.custom_private_dns_zone[each.key] ? each.value.dns_prefix : null

  private_cluster_enabled             = each.value.private_cluster_enabled
  private_dns_zone_id                 = each.value.private_dns_zone_id
  private_cluster_public_fqdn_enabled = each.value.private_cluster_public_fqdn_enabled

  oidc_issuer_enabled               = each.value.oidc_issuer_enabled
  workload_identity_enabled         = each.value.workload_identity_enabled
  role_based_access_control_enabled = each.value.role_based_access_control_enabled

  default_node_pool {
    name                 = each.value.default_node_pool.name
    vm_size              = each.value.default_node_pool.vm_size
    node_count           = each.value.default_node_pool.auto_scaling_enabled ? null : each.value.default_node_pool.node_count
    auto_scaling_enabled = each.value.default_node_pool.auto_scaling_enabled
    min_count            = each.value.default_node_pool.min_count
    max_count            = each.value.default_node_pool.max_count
    max_pods             = each.value.default_node_pool.max_pods
    os_disk_size_gb      = each.value.default_node_pool.os_disk_size_gb
    zones                = each.value.default_node_pool.zones
    vnet_subnet_id       = each.value.default_node_pool.vnet_subnet_id
    type                 = each.value.default_node_pool.type

    upgrade_settings {
      max_surge = each.value.default_node_pool.upgrade_settings.max_surge
    }
  }

  identity {
    type         = each.value.identity.type
    identity_ids = each.value.identity.identity_ids
  }

  dynamic "api_server_access_profile" {
    for_each = each.value.api_server_access_profile != null ? [each.value.api_server_access_profile] : []

    content {
      authorized_ip_ranges = api_server_access_profile.value.authorized_ip_ranges
    }
  }

  dynamic "azure_active_directory_role_based_access_control" {
    for_each = each.value.azure_active_directory_role_based_access_control != null ? [each.value.azure_active_directory_role_based_access_control] : []

    content {
      tenant_id              = azure_active_directory_role_based_access_control.value.tenant_id
      admin_group_object_ids = azure_active_directory_role_based_access_control.value.admin_group_object_ids
      azure_rbac_enabled     = azure_active_directory_role_based_access_control.value.azure_rbac_enabled
    }
  }

  network_profile {
    network_plugin      = each.value.network_profile.network_plugin
    network_plugin_mode = each.value.network_profile.network_plugin_mode
    network_policy      = each.value.network_profile.network_policy
    network_data_plane  = each.value.network_profile.network_data_plane
    service_cidr        = each.value.network_profile.service_cidr
    dns_service_ip      = each.value.network_profile.dns_service_ip
    pod_cidr            = each.value.network_profile.pod_cidr
    ip_versions         = each.value.network_profile.ip_versions
    load_balancer_sku   = each.value.network_profile.load_balancer_sku
    outbound_type       = each.value.network_profile.outbound_type
  }

  tags = each.value.tags
}
