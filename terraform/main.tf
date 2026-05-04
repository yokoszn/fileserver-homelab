terraform {
  required_version = ">= 1.6"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.46"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = true # set to false when using a CA-issued certificate
}

resource "proxmox_virtual_environment_vm" "fileserver" {
  name      = var.vm_name
  node_name = var.vm_node
  vm_id     = var.vm_id

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 2048
  }

  # OS disk — 32 GB
  disk {
    datastore_id = "local-lvm"
    size         = 32
    interface    = "virtio0"
    file_format  = "raw"
  }

  # Data disk — 150 GB, partitioned by LVM inside the VM
  disk {
    datastore_id = "local-lvm"
    size         = 150
    interface    = "virtio1"
    file_format  = "raw"
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.vm_ip
        gateway = var.vm_gateway
      }
    }

    dns {
      servers = ["1.1.1.1", "8.8.8.8"]
    }

    user_account {
      username = "ansible"
      keys     = [var.ssh_public_key]
    }
  }

  boot_order = ["virtio0"]

  agent {
    enabled = true
  }
}
