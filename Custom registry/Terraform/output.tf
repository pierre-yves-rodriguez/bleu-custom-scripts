output "ubuntu_vm_public_ip" {
  value       = azurerm_public_ip.vm_pip.ip_address
  description = "Public IP address of the Ubuntu VM (if created)"
}

output "ubuntu_vm_private_ip" {
  value       = azurerm_network_interface.vm_nic.private_ip_address
  description = "Private IP address of the Ubuntu VM"
}

output "ubuntu_vm_name" {
  value       = azurerm_linux_virtual_machine.ubuntu_vm.name
  description = "Name of the Ubuntu VM (if created)"
}

output "admin_username" {
  value       = var.admin_username
  description = "SSH admin username for the Ubuntu VM"
}

# output "vm_admin_username" {
#   value       = azurerm_linux_virtual_machine.ubuntu_vm.admin_username
#   description = "Admin username configured on the VM"
# }

# output "generated_ssh_private_key" {
#   value       = tls_private_key.vm_ssh.private_key_openssh
#   description = "Auto-generated SSH private key for the VM"
#   sensitive   = true
# }

# output "generated_ssh_public_key" {
#   value       = tls_private_key.vm_ssh.public_key_openssh
#   description = "Auto-generated SSH public key for the VM"
# }

output "ssh_connection_command" {
  value       = "ssh -i ~/.ssh/id_rsa ${var.admin_username}@${azurerm_public_ip.vm_pip.ip_address}"
  description = "SSH command to connect to the Ubuntu VM"
}

output "ssh_connection_command_adaptive" {
  value       = "ssh -i \"$HOME/.ssh/id_rsa\" ${var.admin_username}@${azurerm_public_ip.vm_pip.ip_address}"
  description = "SSH command with adaptive home path to connect to the Ubuntu VM"
}