mock_provider "azurerm" {}

run "entrada_minima_e_completa" {
  command = plan

  assert {
    condition     = length(output.virtual_network_ids) == 2
    error_message = "Esperadas duas entradas."
  }
}
