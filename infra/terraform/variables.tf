variable "oci_profile" {
  description = "Profile in ~/.oci/config to authenticate with."
  type        = string
  default     = "DEFAULT"
}

variable "tenancy_ocid" {
  description = "Tenancy OCID (the `tenancy=` line in ~/.oci/config)."
  type        = string
}

variable "region" {
  description = "OCI region. Must be the tenancy's home region for Always Free resources."
  type        = string
  default     = "ap-singapore-1"
}

variable "project_name" {
  description = "Name used for the compartment and as a prefix for resources."
  type        = string
  default     = "deltasocial"
}

variable "ssh_public_key_path" {
  description = "Public key installed for the `ubuntu` user on the server."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_allowed_cidr" {
  description = "Who may reach SSH (port 22). Password login is disabled, so 0.0.0.0/0 is workable; narrow it if you have a fixed IP."
  type        = string
  default     = "0.0.0.0/0"
}

# Always Free allows 4 OCPUs + 24 GB across all A1 instances. Going above
# this costs money once the trial credit ends, so the validation blocks it.
variable "instance_ocpus" {
  description = "Ampere A1 OCPUs."
  type        = number
  default     = 4

  validation {
    condition     = var.instance_ocpus >= 1 && var.instance_ocpus <= 4
    error_message = "Always Free covers at most 4 A1 OCPUs."
  }
}

variable "instance_memory_gb" {
  description = "Ampere A1 memory in GB."
  type        = number
  default     = 24

  validation {
    condition     = var.instance_memory_gb >= 1 && var.instance_memory_gb <= 24
    error_message = "Always Free covers at most 24 GB of A1 memory."
  }
}

variable "boot_volume_gb" {
  description = "Boot volume size. Always Free covers 200 GB of block storage in total."
  type        = number
  default     = 100

  validation {
    condition     = var.boot_volume_gb >= 50 && var.boot_volume_gb <= 200
    error_message = "Boot volume must be 50–200 GB to stay within Always Free."
  }
}

variable "duckdns_domain" {
  description = "DuckDNS subdomain (without .duckdns.org) to point at the server."
  type        = string
  default     = "deltasocial"
}

variable "duckdns_token" {
  description = "DuckDNS token. Pass via the TF_VAR_duckdns_token environment variable; never commit it."
  type        = string
  sensitive   = true
}

variable "budget_alert_user_ocid" {
  description = "OCI user whose email receives budget alerts (the `user=` line in ~/.oci/config)."
  type        = string
}

variable "budget_amount" {
  description = "Monthly budget in the account's currency. Alerts fire on any actual spend and on a forecast above this."
  type        = number
  default     = 1
}
