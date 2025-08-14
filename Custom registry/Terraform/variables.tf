variable "subscription_id" {
  type        = string
  description = "Azure subscription ID"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "vm_size" {
  type        = string
  description = "Size of the VM"
  default     = "Standard_B2s"
}

variable "vm_name" {
  type        = string
  description = "Name of the virtual machine"
}

variable "vm_vnet" {
  type        = string
  description = "Name of the existing virtual network"
}

variable "vm_subnet" {
  type        = string
  description = "Name of the existing subnet"
}

variable "environment" {
  type        = string
  description = "Environment tag"
  default     = "dev"
}

variable "admin_username" {
  type        = string
  description = "Admin username for the VM"
  default     = "azureuser"
}

variable "public_key_path" {
  type        = string
  description = "Path to SSH public key file"
  default     = "~/.ssh/id_rsa.pub"
}
