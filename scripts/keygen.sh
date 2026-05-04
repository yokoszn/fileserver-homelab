#!/usr/bin/env bash
# Generate SSH keypairs for Terraform and Ansible.
#
# Two keypairs are produced:
#   ~/.ssh/iris_terraform   — public key injected into VMs via cloud-init
#   ~/.ssh/iris_ansible     — private key used for ongoing Ansible SSH access
#
# Run once, before `terraform apply`.

set -euo pipefail

mkdir -p ~/.ssh
chmod 700 ~/.ssh

if [[ ! -f ~/.ssh/iris_ansible ]]; then
    ssh-keygen -t ed25519 -C "ansible@iris" -f ~/.ssh/iris_ansible
else
    echo "~/.ssh/iris_ansible already exists, skipping."
fi

if [[ ! -f ~/.ssh/iris_terraform ]]; then
    ssh-keygen -t ed25519 -C "terraform@iris" -f ~/.ssh/iris_terraform
else
    echo "~/.ssh/iris_terraform already exists, skipping."
fi

cat <<EOF

Keys ready:
  Ansible private key:    ~/.ssh/iris_ansible
  Ansible public key:     ~/.ssh/iris_ansible.pub
  Terraform public key:   ~/.ssh/iris_terraform.pub  (paste into terraform.tfvars)

Add the Ansible key to your agent for this session:
  eval \$(ssh-agent)
  ssh-add ~/.ssh/iris_ansible
EOF
