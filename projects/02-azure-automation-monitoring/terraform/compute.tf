
resource "azurerm_network_interface" "vm" {
  name                = "nic-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.monitoring.location
  resource_group_name = azurerm_resource_group.monitoring.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.common_tags
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm-portfolio-lab"
  resource_group_name = azurerm_resource_group.monitoring.name
  location            = azurerm_resource_group.monitoring.location
  size                = "Standard_B2ls_v2"
  identity {
    type = "SystemAssigned"
  }


  admin_username                  = "azureadmin"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm.id
  ]
  depends_on = [
    azurerm_nat_gateway_public_ip_association.vm,
    azurerm_subnet_nat_gateway_association.vm
  ]

  admin_ssh_key {
    username   = "azureadmin"
    public_key = file(pathexpand("~/.ssh/azure-portfolio.pub"))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 32
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = local.common_tags
}
