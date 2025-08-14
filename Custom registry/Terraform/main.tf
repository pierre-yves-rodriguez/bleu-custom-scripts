data "azurerm_virtual_network" "existing_vnet" {
  name                = var.vm_vnet
  resource_group_name = var.resource_group_name
}

data "azurerm_subnet" "existing_subnet" {
  name                 = var.vm_subnet
  virtual_network_name = var.vm_vnet
  resource_group_name  = var.resource_group_name
}

resource "azurerm_public_ip" "vm_pip" {
  name                = "pip-${var.vm_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Environment = var.environment
  }
}

resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-${var.vm_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.existing_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip.id
    primary                       = true
  }

  tags = {
    Environment = var.environment
  }
}

# resource "tls_private_key" "vm_ssh" {
#   algorithm = "RSA"
#   rsa_bits  = 2048
# }

resource "azurerm_linux_virtual_machine" "ubuntu_vm" {
  name                            = var.vm_name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    #public_key = tls_private_key.vm_ssh.public_key_openssh
    public_key = file(var.public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # "Canonical:0001-com-ubuntu-server-jammy:22_04-lts:22.04.202505210"
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "22.04.202505210"
  }

  tags = {
    Environment = var.environment
  }
}