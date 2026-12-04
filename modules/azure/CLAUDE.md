# Azure modules (work in progress)

- Excluded from CI (`SKIP_DIRS`, Checkov `--skip-path modules/azure`). Remove those exclusions and add the module to the CI matrix and `MODULE_DIRS` once it passes.
- Known gaps: no `versions.tf`, `outputs.tf` or `README.md` per module; `vnet/Subnet/*.tf` reference undeclared `azurerm_resource_group`/`azurerm_virtual_network` resources; `virtual-machine` references an undeclared `azurerm_network_interface.this`; `aks` and `storage` don't exist yet.
- Target scenario is in `README.md` in this folder (VNet + subnets, Linux VM with NSG allowing only 22/80 from specific IPs, storage account, single resource group).
