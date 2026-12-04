resource "azurerm_subnet" "redis" {
  name                 = "redis-subnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
    service_endpoints    = ["Microsoft.Cache"]
    delegation {
        name = "redis-delegation"
        service_delegation {
            name = "Microsoft.Cache/redis"
            actions = [
            "Microsoft.Network/virtualNetworks/subnets/join/action",
            "Microsoft.Network/virtualNetworks/subnets/read"
            ]
        }
        }
}
