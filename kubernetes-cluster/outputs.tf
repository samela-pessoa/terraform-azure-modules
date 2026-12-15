# IDs
output "kubernetes_cluster_ids" {
  description = "IDs dos clusters, por chave."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.id }
}

output "node_resource_groups" {
  description = "Resource group dos nós de cada cluster."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.node_resource_group }
}

# Versão
output "current_kubernetes_versions" {
  description = "Versão do Kubernetes em execução."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.current_kubernetes_version }
}

# Endpoints
output "cluster_fqdns" {
  description = "FQDN público (clusters públicos)."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.fqdn }
}

output "cluster_private_fqdns" {
  description = "FQDN privado (clusters privados)."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.private_fqdn }
}

# Identidade
output "cluster_identities" {
  description = "principal_id e tenant_id da identidade de cada cluster."
  value = {
    for k, v in azurerm_kubernetes_cluster.kubernetes_cluster :
    k => {
      principal_id = v.identity[0].principal_id
      tenant_id    = v.identity[0].tenant_id
    }
  }
}

output "oidc_issuer_urls" {
  description = "URL do emissor OIDC, usada na federação do workload identity."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.oidc_issuer_url }
}

# Segredos
output "kube_config_raw" {
  description = "Kubeconfig de usuário."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.kube_config_raw }
  sensitive   = true
}

output "kube_admin_config_raw" {
  description = "Kubeconfig administrativo, quando a conta local está disponível."
  value       = { for k, v in azurerm_kubernetes_cluster.kubernetes_cluster : k => v.kube_admin_config_raw }
  sensitive   = true
}
