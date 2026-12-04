resource "azurerm_linux_virtual_machine" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.size
  admin_username      = var.admin_username
  admin_password      = var.admin_password

  network_interface_ids = [
    azurerm_network_interface.this.id,
  ]
  computer_name       = var.computer_name
  disable_password_authentication = var.disable_password_authentication

  os_disk {
    name = "${var.name}-osdisk"
    caching              = var.caching
    storage_account_type = var.storage_account_type
    disk_size_gb         = var.disk_size_gb
    write_accelerator_enabled = var.write_accelerator_enabled
  }

  source_image_reference {
    publisher = var.publisher
    offer     = var.offer
    sku       = var.sku
    version   = var.version
  }

  custom_data = base64encode(var.custom_data)
  tags        = var.tags
}