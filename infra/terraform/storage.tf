data "oci_objectstorage_namespace" "this" {
  compartment_id = var.tenancy_ocid
}

# Private bucket for database and upload backups (Always Free: 20 GB).
resource "oci_objectstorage_bucket" "backups" {
  compartment_id = local.compartment_id
  namespace      = data.oci_objectstorage_namespace.this.namespace
  name           = "${var.project_name}-backups"
  access_type    = "NoPublicAccess"
  storage_tier   = "Standard"
  versioning     = "Disabled"
}

# Delete backups older than 30 days so the bucket stays inside the free 20 GB.
resource "oci_objectstorage_object_lifecycle_policy" "backups" {
  namespace = data.oci_objectstorage_namespace.this.namespace
  bucket    = oci_objectstorage_bucket.backups.name

  depends_on = [oci_identity_policy.objectstorage_lifecycle]

  rules {
    name        = "expire-old-backups"
    action      = "DELETE"
    is_enabled  = true
    time_amount = 30
    time_unit   = "DAYS"

    target = "objects"
  }
}

# Object Storage must be allowed to delete objects before a lifecycle
# policy with a DELETE rule is accepted.
resource "oci_identity_policy" "objectstorage_lifecycle" {
  compartment_id = var.tenancy_ocid
  name           = "${var.project_name}-objectstorage-lifecycle"
  description    = "Lets Object Storage apply lifecycle rules in the ${var.project_name} compartment"
  statements = [
    "Allow service objectstorage-${var.region} to manage object-family in compartment ${oci_identity_compartment.this.name}",
  ]
}
