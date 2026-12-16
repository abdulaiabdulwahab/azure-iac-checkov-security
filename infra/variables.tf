variable "location" {
  description = "Azure region for this standalone lab."
  type        = string
  default     = "canadacentral"
}

variable "vm_size" {
  description = "Choose an available VM SKU if you opt to deploy."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "ssh_public_key" {
  description = "Your SSH *public* key; only needed for terraform plan/apply."
  type        = string
}
