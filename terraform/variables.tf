variable "proxmox_endpoint" {
  description = "Proxmox API endpoint, e.g. https://pve.example.com:8006"
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox API token, e.g. terraform@pve!terraform-token=<secret>"
  type        = string
  sensitive   = true
}

variable "ssh_public_key" {
  description = "Ansible SSH public key to inject into the VM via cloud-init"
  type        = string
}

variable "vm_ip" {
  description = "Static IP for the file server VM, in CIDR form"
  type        = string
  default     = "192.168.1.50/24"
}

variable "vm_gateway" {
  description = "Default gateway IP for the file server VM"
  type        = string
  default     = "192.168.1.1"
}

variable "vm_node" {
  description = "Proxmox node name to create the VM on"
  type        = string
  default     = "pve"
}

variable "vm_id" {
  description = "Proxmox VM ID"
  type        = number
  default     = 101
}

variable "vm_name" {
  description = "VM name registered in Proxmox"
  type        = string
  default     = "fileserver"
}
