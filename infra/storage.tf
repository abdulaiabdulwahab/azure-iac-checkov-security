resource "azurerm_storage_account" "lab" {
  name                     = "stiacscan${random_string.storage_suffix.result}"
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # Keep blobs private and the public Storage endpoint disabled.
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = false

  # Defense in depth: do not allow unsolicited networks.
  network_rules {
    default_action             = "Deny"
    bypass                     = ["None"]
    virtual_network_subnet_ids = [azurerm_subnet.private.id]
  }

  tags = {
    project = "project6-iac-security"
  }
}
