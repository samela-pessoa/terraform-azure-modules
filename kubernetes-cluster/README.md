# kubernetes-cluster

Clusters AKS. O padrão é cluster privado, identidade `SystemAssigned`, workload identity e Azure CNI Overlay.

## O que cria

- `azurerm_kubernetes_cluster`

## Variável `kubernetes_clusters`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `resource_group_name` | sim |  |
| `location` | sim |  |
| `kubernetes_version` | não | definida pelo Azure |
| `sku_tier` | não | `Free` |
| `dns_prefix` | sim |  |
| `private_cluster_enabled` | não | `true` |
| `private_dns_zone_id` | não | `System` |
| `private_cluster_public_fqdn_enabled` | não | `false` |
| `oidc_issuer_enabled` | não | `true` |
| `workload_identity_enabled` | não | `true` |
| `default_node_pool.name` | sim |  |
| `default_node_pool.vm_size` | sim |  |
| `default_node_pool.node_count` | não | `2`, ignorado com autoscaling |
| `default_node_pool.auto_scaling_enabled` | não | `false` |
| `default_node_pool.min_count` | não | nenhum, usado com autoscaling |
| `default_node_pool.max_count` | não | nenhum, usado com autoscaling |
| `default_node_pool.max_pods` | não | definido pelo Azure |
| `default_node_pool.os_disk_size_gb` | não | definido pelo Azure |
| `default_node_pool.zones` | não | sem zona |
| `default_node_pool.vnet_subnet_id` | não | VNet criada pelo AKS |
| `default_node_pool.type` | não | `VirtualMachineScaleSets` |
| `default_node_pool.upgrade_settings.max_surge` | não | `10%` |
| `identity.type` | não | `SystemAssigned` |
| `identity.identity_ids` | não | nenhum, usado com `UserAssigned` |
| `api_server_access_profile` | não | sem restrição por IP |
| `api_server_access_profile.authorized_ip_ranges` | não | nenhuma |
| `role_based_access_control_enabled` | não | `true` |
| `azure_active_directory_role_based_access_control` | não | sem integração |
| `azure_active_directory_role_based_access_control.tenant_id` | não | tenant da subscription |
| `azure_active_directory_role_based_access_control.admin_group_object_ids` | não | nenhum |
| `azure_active_directory_role_based_access_control.azure_rbac_enabled` | não | `true` |
| `network_profile.network_plugin` | não | `azure` |
| `network_profile.network_plugin_mode` | não | `overlay` |
| `network_profile.network_policy` | não | nenhuma |
| `network_profile.network_data_plane` | não | `azure` |
| `network_profile.service_cidr` | não | definido pelo Azure |
| `network_profile.dns_service_ip` | não | definido pelo Azure |
| `network_profile.pod_cidr` | não | definido pelo Azure |
| `network_profile.ip_versions` | não | definido pelo Azure (IPv4) |
| `network_profile.load_balancer_sku` | não | `standard` |
| `network_profile.outbound_type` | não | `loadBalancer` |
| `tags` | não | `{}` |

## Exemplo

```hcl
module "kubernetes_cluster" {
  source = "git::https://github.com/samela-pessoa/terraform-azure-modules.git//kubernetes-cluster?ref=v1.0.0"

  kubernetes_clusters = {
    exemplo = {
      name                = "aks-exemplo-dev"
      resource_group_name = "rg-exemplo-dev"
      location            = "brazilsouth"
      dns_prefix          = "aks-exemplo-dev"
      default_node_pool = {
        name    = "system"
        vm_size = "Standard_D2s_v5"
      }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `kubernetes_cluster_ids` | ID por cluster |
| `node_resource_groups` | Resource group dos nós |
| `current_kubernetes_versions` | Versão em execução |
| `cluster_fqdns / cluster_private_fqdns` | Endereço da API |
| `cluster_identities` | `principal_id` e `tenant_id` |
| `oidc_issuer_urls` | Emissor OIDC |
| `kube_config_raw / kube_admin_config_raw` | Kubeconfig (`sensitive`) |

## Pontos de atenção

- O AKS aceita `dns_prefix` ou `dns_prefix_private_cluster`. O módulo usa o segundo só em cluster privado com zona DNS própria.
- Zona DNS própria exige identidade `UserAssigned`.
- Com subnet própria, a identidade do cluster precisa de `Network Contributor` na subnet. O módulo não cria essa atribuição.

## Validação

```bash
cd kubernetes-cluster
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, azurerm 4.53.0). Ainda não houve `apply` desta versão.
