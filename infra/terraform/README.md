# Oracle Cloud infrastructure

Terraform for the DeltaSocial production server on Oracle Cloud (Always Free tier, `ap-singapore-1`).

| File | Creates |
|------|---------|
| `network.tf` | Compartment `deltasocial`, VCN, public subnet, internet gateway, firewall (22, 80, 443 only) |
| `compute.tf` | Ampere A1 (ARM) Ubuntu 24.04 server; points `deltasocial.duckdns.org` at its IP |
| `cloud-init.yaml` | First boot: Docker + Compose, SSH key-only login, fail2ban, auto security updates, opens 80/443 in the OS firewall |
| `storage.tf` | Private backup bucket; backups older than 30 days are deleted |

The size variables refuse values above the Always Free limits (4 OCPU, 24 GB RAM, 200 GB disk).

## Prerequisites

- `~/.oci/config` with an API key for your Oracle user ([how](https://docs.oracle.com/iaas/Content/API/Concepts/apisigningkey.htm))
- An SSH key at `~/.ssh/id_ed25519.pub` (or set `ssh_public_key_path`)
- A DuckDNS token

## Usage

```bash
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars   # set tenancy_ocid
export TF_VAR_duckdns_token=...                # never commit this
terraform init
terraform plan
terraform apply
```

### "Out of host capacity"

Free ARM capacity in busy regions runs out often. `./retry-apply.sh [interval_seconds] [max_hours]`
re-runs `terraform apply` until it succeeds (default: every 2 minutes for 12 hours). A smaller size
(`instance_ocpus = 2`, `instance_memory_gb = 12` in `terraform.tfvars`) gets capacity more easily and can
be raised later; check that the plan says "update in-place" before applying.

## State

State is stored locally (`terraform.tfstate`, git-ignored). Keep a copy somewhere safe: without it,
Terraform can no longer manage the existing resources.
