# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

OpenTofu configuration that provisions an EC2 instance on AWS and installs k3s (lightweight Kubernetes) using Ansible. The infrastructure is fully automated - a single `tofu apply` creates the VPC, networking, EC2 instance, and runs Ansible provisioning.

## Commands

```bash
# Deploy (init creates key pair and terraform.tfvars automatically)
make init
make apply

# Other targets
make plan         # Preview changes
make destroy      # Tear down infrastructure
make ssh          # SSH into the instance
make kubeconfig   # Fetch and configure kubeconfig locally
make ansible      # Re-run Ansible playbook manually
make keypair      # Create AWS key pair only
make clean        # Remove generated files (keeps key)
make clean-all    # Remove everything including AWS key pair

# Custom key name
make init KEY_NAME=my-custom-key
```

## Architecture

**Provisioning Flow:**
1. OpenTofu creates AWS infrastructure (VPC, subnet, security group, EC2)
2. `local_file` resource generates `ansible/inventory.ini` from template
3. `null_resource` waits for SSH, then runs Ansible playbook
4. Ansible installs k3s on the Ubuntu instance

**Key Configuration:**
- `main.tf:36` - AMI selection logic (uses latest Ubuntu 22.04 if not specified)
- `main.tf:176` - Ansible provisioner that triggers on instance creation
- `ansible/playbook.yml:6` - k3s version pinned to `v1.29.0+k3s1`
- Security group opens ports: 22 (SSH), 6443 (k8s API), 80, 443

**Required Variables (no defaults):**
- `key_name` - AWS SSH key pair name
- `private_key_path` - Local path to private key file
