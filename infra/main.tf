resource "azurerm_resource_group" "lab" {
  name     = "rg-iac-security-project6"
  location = var.location

  tags = {
    project     = "project6-iac-security"
    environment = "lab"
  }
}

resource "random_string" "storage_suffix" {
  length  = 8
  lower   = true
  upper   = false
  numeric = true
  special = false
}
