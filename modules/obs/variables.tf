#+------------------------------------------------+
#|                   BUCKET                       |
#+------------------------------------------------+
variable "bucket_name" {
  description = "Globally unique bucket name (3-63 chars: lowercase letters, digits, hyphens, periods)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3-63 characters of lowercase letters, digits, hyphens or periods, starting and ending with a letter or digit."
  }
}

variable "edge_location" {
  description = "AZ ID of the Intelligent Edge Cloud site (e.g. af-south-1-los1a). Null = regular regional bucket. Changing it recreates the bucket."
  type        = string
  default     = null
}

variable "storage_class" {
  description = "Default storage class"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "WARM", "COLD"], var.storage_class)
    error_message = "storage_class must be STANDARD, WARM or COLD."
  }
}

variable "acl" {
  description = "Bucket ACL"
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "public-read", "public-read-write", "log-delivery-write"], var.acl)
    error_message = "acl must be private, public-read, public-read-write or log-delivery-write."
  }
}

variable "versioning" {
  description = "Enable object versioning (can be suspended later, not fully disabled)"
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "Delete all objects when the bucket is destroyed"
  type        = bool
  default     = false
}

#+------------------------------------------------+
#|                 ENCRYPTION                     |
#+------------------------------------------------+
variable "encryption" {
  description = "Enable default server-side encryption"
  type        = bool
  default     = false
}

variable "sse_algorithm" {
  description = "Server-side encryption algorithm (used only when encryption = true)"
  type        = string
  default     = "kms"

  validation {
    condition     = contains(["kms", "AES256"], var.sse_algorithm)
    error_message = "sse_algorithm must be kms or AES256."
  }
}

variable "kms_key_id" {
  description = "KMS key ID (used only when encryption = true and sse_algorithm = kms; null = default key)"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to the bucket"
  type        = map(string)
  default     = {}
}
