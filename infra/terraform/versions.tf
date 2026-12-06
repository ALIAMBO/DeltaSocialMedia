terraform {
  required_version = ">= 1.6"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 9.15"
    }
  }
}

# Credentials come from ~/.oci/config (profile DEFAULT): user, fingerprint,
# tenancy, region and the private key file. Nothing secret lives in this repo.
provider "oci" {
  config_file_profile = var.oci_profile
  region              = var.region
}
