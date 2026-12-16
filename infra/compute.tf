resource "azurerm_network_interface" "vm" {
  name                  = "nic-iac-vm-p6"
  location              = azurerm_resource_group.lab.location
  resource_group_name   = azurerm_resource_group.lab.name
  ip_forwarding_enabled = false

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.private.id
    private_ip_address_allocation = "Dynamic"
    # No public IP is attached to this VM.
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = "vm-iac-security-p6"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  size                = var.vm_size
  admin_username      = "azureadmin"

  network_interface_ids = [azurerm_network_interface.vm.id]

  # Key authentication, managed disk, and host-level disk encryption.
  disable_password_authentication = true
  encryption_at_host_enabled      = true
  provision_vm_agent              = true

  admin_ssh_key {
    username   = "azureadmin"
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }

  # Azure-managed boot diagnostics (no custom Storage account needed).
  boot_diagnostics {}

  tags = {
    project = "project6-iac-security"
  }
}
