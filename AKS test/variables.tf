variable "subscription_id" {
  type        = string
  description = "Azure subscription ID"
}

variable "location" {
  type        = string
  description = "Azure region"
  default     = "West Europe"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name"
}

variable "cluster_name" {
  type        = string
  description = "AKS cluster name"
}

variable "dns_prefix" {
  type        = string
  description = "DNS prefix for the cluster"
}

variable "node_count" {
  type        = number
  description = "Number of nodes in the default node pool"
  default     = 1
}

variable "vm_size" {
  type        = string
  description = "Size of the VMs in the default node pool"
  default     = "Standard_B2s"
}

variable "environment" {
  type        = string
  description = "Environment tag"
  default     = "dev"
}

variable "admin_username" {
  type        = string
  description = "Admin username for AKS nodes"
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  type        = string
  description = "Path to SSH public key file"
}

variable "create_vm" {
  type        = bool
  description = "Whether to create the Ubuntu virtual machine"
  default     = false
}

variable "admin_password" {
  type        = string
  description = "Admin password for the virtual machine"
  default     = ""
  sensitive   = true
}
