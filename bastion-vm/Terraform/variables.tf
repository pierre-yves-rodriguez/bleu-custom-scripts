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

variable "vm_count" {
  type        = number
  description = "Number of VMs to create"
  default     = 5
}

variable "admin_password" {
  type        = string
  description = "Admin password for Windows VMs (provide via tfvars or environment)"
  sensitive   = true
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the created virtual network"
  default     = ["10.0.0.0/16"]
}

variable "subnet_address_prefix" {
  type        = string
  description = "CIDR prefix for the created subnet"
  default     = "10.0.1.0/24"
}
