#+------------------------------------------------+
#|                  OBS BUCKET                    |
#+------------------------------------------------+
resource "huaweicloud_obs_bucket" "obs" {
  bucket        = var.bucket_name
  storage_class = var.storage_class
  acl           = var.acl
  versioning    = var.versioning
  force_destroy = var.force_destroy

  # Intelligent Edge Cloud (IEC) site: the AZ ID of the edge site,
  # e.g. af-south-1-los1a. Null creates a regular regional bucket.
  edge_location = var.edge_location

  # Server-side encryption (optional)
  encryption    = var.encryption
  sse_algorithm = var.encryption ? var.sse_algorithm : null
  kms_key_id    = var.encryption && var.sse_algorithm == "kms" ? var.kms_key_id : null

  tags = var.tags
}
