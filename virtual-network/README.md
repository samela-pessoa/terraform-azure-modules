# virtual-network

Virtual Networks no Azure, com subnets e NSG opcional por subnet.

## O que cria

- `azurerm_virtual_network`
- `azurerm_subnet`
- `azurerm_network_security_group`
- `azurerm_subnet_network_security_group_association`

## Variável `virtual_networks`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `resource_group_name` | sim |  |
| `location` | sim |  |
| `address_space` | sim |  |
| `dns_servers` | não | DNS do Azure |
| `subnets.name` | sim |  |
| `subnets.address_prefixes` | sim |  |
| `subnets.service_endpoints` | não | nenhum |
| `subnets.default_outbound_access_enabled` | não | `true` |
| `subnets.network_security_group` | não | sem NSG |
| `subnets.network_security_group.name` | sim |  |
| `subnets.network_security_group.security_rule` | não | nenhuma regra |
| `subnets.network_security_group.security_rule.name` | sim |  |
| `subnets.network_security_group.security_rule.priority` | sim |  |
| `subnets.network_security_group.security_rule.direction` | sim |  |
| `subnets.network_security_group.security_rule.access` | sim |  |
| `subnets.network_security_group.security_rule.protocol` | sim |  |
| `subnets.network_security_group.security_rule.source_port_range` | não | `*` |
| `subnets.network_security_group.security_rule.destination_port_range` | sim |  |
| `subnets.network_security_group.security_rule.source_address_prefix` | sim |  |
| `subnets.network_security_group.security_rule.destination_address_prefix` | não | `*` |
| `tags` | não | `{}` |

## Exemplo

```hcl
module "virtual_network" {
  source = "git::https://github.com/samela-pessoa/terraform-azure-modules.git//virtual-network?ref=v1.0.0"

  virtual_networks = {
    exemplo = {
      name                = "vnet-exemplo-dev"
      resource_group_name = "rg-exemplo-dev"
      location            = "brazilsouth"
      address_space       = ["10.10.0.0/16"]
      subnets = {
        aks = { name = "snet-aks-exemplo-dev", address_prefixes = ["10.10.0.0/22"] }
      }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `virtual_network_ids` | ID por rede |
| `subnet_ids` | ID por subnet, chave `rede.subnet` |
| `network_security_group_ids` | ID por NSG, chave `rede.subnet` |

## Validação

```bash
cd virtual-network
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, azurerm 4.53.0). Ainda não houve `apply` desta versão.
