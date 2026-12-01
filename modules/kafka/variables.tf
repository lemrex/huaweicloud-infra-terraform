#+------------------------------------------------+
#|                  INSTANCE                      |
#+------------------------------------------------+
variable "kafka_name" {
  description = "Name of the Kafka instance (4-64 chars, starts with a letter)"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_-]{3,63}$", var.kafka_name))
    error_message = "kafka_name must be 4-64 characters, start with a letter, and contain only letters, digits, hyphens or underscores."
  }
}

variable "engine_version" {
  description = "Kafka engine version. Changing it recreates the instance."
  type        = string
  default     = "2.7"
}

variable "charging_mode" {
  description = "Billing mode. Changing it recreates the instance."
  type        = string
  default     = "postPaid"

  validation {
    condition     = contains(["postPaid", "prePaid"], var.charging_mode)
    error_message = "charging_mode must be postPaid or prePaid."
  }
}

#+------------------------------------------------+
#|              FLAVOR AND STORAGE                |
#+------------------------------------------------+
variable "flavor_id" {
  description = "Kafka flavor API ID (e.g. c6.2u4g.single, c6.2u4g.cluster). Not the console name kafka.2u4g.single."
  type        = string
}

variable "broker_num" {
  description = "Number of brokers (1 for single-node flavors)"
  type        = number
  default     = 1

  validation {
    condition     = var.broker_num >= 1
    error_message = "broker_num must be at least 1."
  }
}

variable "storage_spec_code" {
  description = "Disk type: dms.physical.storage.ultra.v2 (Ultra-high I/O) or dms.physical.storage.high.v2 (High I/O). Changing it recreates the instance."
  type        = string
  default     = "dms.physical.storage.ultra.v2"

  validation {
    condition     = contains(["dms.physical.storage.ultra.v2", "dms.physical.storage.high.v2"], var.storage_spec_code)
    error_message = "storage_spec_code must be dms.physical.storage.ultra.v2 or dms.physical.storage.high.v2."
  }
}

variable "storage_space" {
  description = "Total storage space in GB"
  type        = number

  validation {
    condition     = var.storage_space >= 100
    error_message = "storage_space must be at least 100 GB."
  }
}

#+------------------------------------------------+
#|                  NETWORKING                    |
#+------------------------------------------------+
variable "availability_zones" {
  description = "AZs for the instance: one AZ, or at least three (never two). Changing it recreates the instance."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 1 || length(var.availability_zones) >= 3
    error_message = "Use one availability zone or at least three; two is not supported."
  }
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet"
  type        = string
}

variable "security_group_id" {
  description = "ID of the security group"
  type        = string
}

#+------------------------------------------------+
#|              ACCESS (OPTIONAL)                 |
#+------------------------------------------------+
variable "ssl_enable" {
  description = "Enable SASL/SSL access. Changing it recreates the instance."
  type        = bool
  default     = false
}

variable "access_user" {
  description = "SASL username (used only when ssl_enable = true)"
  type        = string
  default     = null
}

variable "access_password" {
  description = "SASL password, 8-32 chars (used only when ssl_enable = true)"
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.ssl_enable ? (var.access_user != null && var.access_password != null) : true
    error_message = "access_user and access_password are required when ssl_enable = true."
  }
}

variable "tags" {
  description = "Tags applied to the instance"
  type        = map(string)
  default     = {}
}
