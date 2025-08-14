output "kube_config" {
  value     = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive = true
}

output "cluster_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "resource_group" {
  value = azurerm_resource_group.rg.name
}

output "bastion_subnet_id" {
  value       = azurerm_subnet.bastion_subnet.id
  description = "ID of the Bastion subnet for manual deployment"
}

output "bastion_public_ip_id" {
  value       = azurerm_public_ip.bastion_pip.id
  description = "ID of the public IP for Bastion"
}

output "bastion_public_ip" {
  value       = azurerm_public_ip.bastion_pip.ip_address
  description = "Public IP address for Bastion"
}

output "vnet_name" {
  value       = azurerm_virtual_network.vnet.name
  description = "Name of the virtual network"
}

output "aks_subnet_id" {
  value       = azurerm_subnet.aks_subnet.id
  description = "ID of the AKS subnet"
}

output "ubuntu_vm_public_ip" {
  value       = var.create_vm ? azurerm_public_ip.vm_pip[0].ip_address : null
  description = "Public IP address of the Ubuntu VM (if created)"
}

output "ubuntu_vm_name" {
  value       = var.create_vm ? azurerm_linux_virtual_machine.ubuntu_vm[0].name : null
  description = "Name of the Ubuntu VM (if created)"
}

output "vm_created" {
  value       = var.create_vm
  description = "Whether the VM was created"
}
