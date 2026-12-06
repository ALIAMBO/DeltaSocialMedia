data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Latest Canonical Ubuntu 24.04 image built for Ampere (aarch64).
data "oci_core_images" "ubuntu" {
  compartment_id           = var.tenancy_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = "VM.Standard.A1.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

resource "oci_core_instance" "app" {
  compartment_id      = local.compartment_id
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  display_name        = "${var.project_name}-app"
  shape               = "VM.Standard.A1.Flex"

  shape_config {
    ocpus         = var.instance_ocpus
    memory_in_gbs = var.instance_memory_gb
  }

  source_details {
    source_type             = "image"
    source_id               = data.oci_core_images.ubuntu.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_gb
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.public.id
    assign_public_ip = true
    hostname_label   = "app"
  }

  metadata = {
    ssh_authorized_keys = trimspace(file(pathexpand(var.ssh_public_key_path)))
    user_data           = base64encode(file("${path.module}/cloud-init.yaml"))
  }

  # A newer Ubuntu image or an edited cloud-init must not silently rebuild
  # the server (and wipe its data). Replace deliberately with -replace.
  lifecycle {
    ignore_changes = [source_details[0].source_id, metadata["user_data"]]
  }
}

# Point deltasocial.duckdns.org at the server whenever its public IP changes.
resource "terraform_data" "duckdns" {
  triggers_replace = [oci_core_instance.app.public_ip]

  provisioner "local-exec" {
    command = <<-EOT
      result=$(curl -fsS "https://www.duckdns.org/update?domains=$DUCKDNS_DOMAIN&token=$DUCKDNS_TOKEN&ip=$IP")
      test "$result" = "OK" || { echo "DuckDNS update failed: $result"; exit 1; }
      echo "DuckDNS: $DUCKDNS_DOMAIN.duckdns.org -> $IP"
    EOT
    environment = {
      DUCKDNS_DOMAIN = var.duckdns_domain
      DUCKDNS_TOKEN  = var.duckdns_token
      IP             = oci_core_instance.app.public_ip
    }
  }
}
