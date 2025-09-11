output "vm_public_ips" {
  value       = concat([for p in azurerm_public_ip.vm_pip : p.ip_address], [azurerm_public_ip.linux_pip.ip_address])
  description = "Public IP addresses of the VMs (Windows + Linux)"
}

output "vm_private_ips" {
  value       = concat([for nic in azurerm_network_interface.vm_nic : nic.private_ip_address], [azurerm_network_interface.linux_nic.private_ip_address])
  description = "Private IP addresses of the VMs (Windows + Linux)"
}

output "vm_names" {
  value       = concat([for vm in azurerm_windows_virtual_machine.win_vm : vm.name], [azurerm_linux_virtual_machine.linux_vm.name])
  description = "Names of the created VMs"
}

output "admin_username" {
  value       = var.admin_username
  description = "Admin username for the VMs"
}
