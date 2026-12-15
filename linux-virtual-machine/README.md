# linux-virtual-machine

VMs Linux no Azure, sem IP público e com acesso somente por chave SSH.

## O que cria

- `azurerm_network_interface`
- `azurerm_linux_virtual_machine`

## Variável `linux_virtual_machines`

`map(object)` com uma chave por item. Os nomes dos campos seguem a documentação do provider.

Campos com ponto ficam dentro do bloco indicado. Um campo obrigatório dentro de um bloco opcional só é exigido quando o bloco é usado.

| Campo | Obrigatório | Padrão |
|---|---|---|
| `name` | sim |  |
| `resource_group_name` | sim |  |
| `location` | sim |  |
| `size` | sim |  |
| `admin_username` | sim |  |
| `zone` | não | sem zona |
| `custom_data` | não | nenhum |
| `secure_boot_enabled` | não | `true` |
| `vtpm_enabled` | não | `true` |
| `admin_ssh_key.public_key` | sim |  |
| `admin_ssh_key.username` | não | `admin_username` |
| `network_interface.name` | sim |  |
| `network_interface.accelerated_networking_enabled` | não | `false` |
| `network_interface.ip_configuration.name` | não | `internal` |
| `network_interface.ip_configuration.subnet_id` | sim |  |
| `network_interface.ip_configuration.private_ip_address_allocation` | não | `Dynamic` |
| `network_interface.ip_configuration.private_ip_address` | não | nenhum, usado com `Static` |
| `os_disk.caching` | não | `ReadWrite` |
| `os_disk.storage_account_type` | não | `Premium_LRS` |
| `os_disk.disk_size_gb` | não | tamanho da imagem |
| `source_image_reference.publisher` | não | `Canonical` |
| `source_image_reference.offer` | não | `ubuntu-24_04-lts` |
| `source_image_reference.sku` | não | `server` |
| `source_image_reference.version` | não | `latest` |
| `identity` | não | sem identidade |
| `identity.type` | sim |  |
| `identity.identity_ids` | não | nenhum, usado com `UserAssigned` |
| `tags` | não | `{}` |

## Exemplo

```hcl
module "linux_virtual_machine" {
  source = "git::https://github.com/samela-pessoa/terraform-azure-modules.git//linux-virtual-machine?ref=v1.0.0"

  linux_virtual_machines = {
    exemplo = {
      name                = "vm-exemplo-dev"
      resource_group_name = "rg-exemplo-dev"
      location            = "brazilsouth"
      size                = "Standard_B2s_v2"
      admin_username      = "azureadmin"
      admin_ssh_key       = { public_key = var.ssh_public_key }
      network_interface = {
        name             = "nic-exemplo-dev"
        ip_configuration = { subnet_id = var.subnet_id }
      }
    }
  }
}
```

Exemplo com entrada mínima e completa em [`tests/terraform.tfvars.json`](tests/terraform.tfvars.json). O uso junto com os outros módulos está no repositório de infraestrutura.

## Saídas

| Saída | Conteúdo |
|---|---|
| `linux_virtual_machine_ids` | ID por VM |
| `private_ip_addresses` | IP privado por VM |

## Validação

```bash
cd linux-virtual-machine
terraform init
terraform validate
terraform test
```

Validado com `fmt`, `validate` e `test` com provider simulado (Terraform 1.10.2, azurerm 4.53.0). Ainda não houve `apply` desta versão.
