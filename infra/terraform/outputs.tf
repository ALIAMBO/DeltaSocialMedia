output "public_ip" {
  description = "Server public IP."
  value       = oci_core_instance.app.public_ip
}

output "site_url" {
  description = "Where the site will be served once the app is deployed."
  value       = "https://${var.duckdns_domain}.duckdns.org"
}

output "ssh_command" {
  description = "Log in to the server."
  value       = "ssh ubuntu@${oci_core_instance.app.public_ip}"
}

output "backup_bucket" {
  description = "Object Storage bucket for backups."
  value       = "${data.oci_objectstorage_namespace.this.namespace}/${oci_objectstorage_bucket.backups.name}"
}
