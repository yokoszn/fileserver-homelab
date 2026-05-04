output "fileserver_ip" {
  description = "File server VM IP address (CIDR)"
  value       = var.vm_ip
}

output "vm_id" {
  description = "Proxmox VM ID"
  value       = proxmox_virtual_environment_vm.fileserver.vm_id
}

output "vm_name" {
  description = "Proxmox VM name"
  value       = proxmox_virtual_environment_vm.fileserver.name
}
