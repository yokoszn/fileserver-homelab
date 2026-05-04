# fileserver-homelab

Infrastructure-as-code for a Linux file server VM running on Proxmox VE.
Provisions the VM with Terraform, configures the OS and services with Ansible.

This repo accompanies the ICTNWK422 *Install, Configure and Test Network Security*
report and is structured for a small home lab, but it can be adapted for a
small office file server with minimal changes.

## What it builds

A Debian 12 VM on Proxmox VE that provides:

- SMB shares (Samba) and NFS exports for staff/group directories and home dirs
- LVM-backed volumes for `/srv/shares` and `/srv/homes`
- POSIX/group-based access control with separate Linux groups (`staff`, `finance`, `it`)
- UFW host firewall with default-deny
- Fail2ban and `auditd` for authentication monitoring
- `unattended-upgrades` for automatic security patching
- restic-based encrypted nightly backups with retention
- CUPS print server (optional `printing` role)
- Cockpit web UI on port 9090 for ad-hoc administration

## Layout

```
fileserver-homelab/
├── terraform/                 # Proxmox VM provisioning
├── ansible/                   # OS + service configuration
│   ├── hosts.ini
│   ├── site.yml
│   ├── group_vars/all.yml
│   └── roles/
│       ├── base/              # hostname, packages, SSH hardening
│       ├── storage/           # LVM volumes and mounts
│       ├── users/             # groups + named accounts
│       ├── samba/             # SMB shares
│       ├── nfs/               # NFS exports
│       ├── cockpit/           # web admin UI
│       ├── firewall/          # UFW rules
│       ├── backup/            # restic schedule + script
│       ├── printing/          # CUPS print server
│       └── updates/           # unattended-upgrades
├── scripts/keygen.sh          # generates SSH keys for Terraform + Ansible
└── .gitignore
```

## Prerequisites

- Proxmox VE 8.x with API token for an account that can create VMs
- A Debian 12 cloud-image template on Proxmox (or adjust `terraform/main.tf`)
- Workstation with: `terraform` ≥ 1.6, `ansible` ≥ 2.15, `ssh-keygen`, `git`
- Network connectivity from the workstation to the Proxmox API and to the VM after provisioning

## Quick start

```bash
# 1. Generate SSH key pairs
./scripts/keygen.sh

# 2. Configure Terraform variables
cd terraform
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars            # set proxmox endpoint, token, IP, public key

# 3. Provision the VM
terraform init
terraform plan
terraform apply

# 4. Configure the VM
cd ../ansible
$EDITOR group_vars/all.yml          # adjust shares, users, backup target
ansible-playbook -i hosts.ini site.yml
```

## Security notes

**Read this before pushing your fork to a public remote.**

- `terraform/terraform.tfvars` is git-ignored — keep your real Proxmox API token
  there and never commit it.
- `ansible/group_vars/all.yml` ships with `backup_password: "changeme"` as an
  example. For any real deployment, store the restic repository password (and
  any other secrets) in `ansible-vault` and reference them via vars rather than
  committing in plaintext. See [Ansible vault docs](https://docs.ansible.com/ansible/latest/vault_guide/index.html).
- The example IP ranges (`192.168.1.0/24`) are illustrative only. Adjust them
  for your actual network before running `terraform apply` or `ansible-playbook`.
- `provider "proxmox" { insecure = true }` is set for home-lab self-signed
  certificates. Set `insecure = false` and use a proper CA-issued certificate
  in any non-lab environment.
- Default user account `ansible` is created via cloud-init for bootstrap. Its
  authentication is SSH-key only; no password is set.

## Verification

After `ansible-playbook` completes, check:

```bash
# From the VM:
sudo ufw status numbered
sudo systemctl status smbd nfs-kernel-server cockpit.socket
sudo restic -r "$RESTIC_REPOSITORY" snapshots

# From a LAN client:
smbclient -L //fileserver -U <user>
showmount -e fileserver
nmap -p 22,139,445,2049,9090,631 fileserver   # confirm only allowed ports open
```

## License

MIT — see `LICENSE`.
