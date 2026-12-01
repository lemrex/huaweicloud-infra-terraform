#+------------------------------------------------+
#|                  INSTANCE                      |
#+------------------------------------------------+
variable "rds_name" {
  description = "Name of the RDS instance"
  type        = string
}

variable "rds_flavor" {
  description = "RDS instance flavor (e.g. rds.mysql.iec.n1.large.2)"
  type        = string
}

variable "charging_mode" {
  description = "Billing mode of the instance"
  type        = string
  default     = "postPaid"

  validation {
    condition     = contains(["postPaid", "prePaid"], var.charging_mode)
    error_message = "charging_mode must be postPaid or prePaid."
  }
}

#+------------------------------------------------+
#|                  DATABASE                      |
#+------------------------------------------------+
variable "db_type" {
  description = "Database engine"
  type        = string
  default     = "MySQL"

  validation {
    condition     = contains(["MySQL", "PostgreSQL", "SQLServer", "MariaDB"], var.db_type)
    error_message = "db_type must be MySQL, PostgreSQL, SQLServer or MariaDB."
  }
}

variable "db_version" {
  description = "Database engine version"
  type        = string
  default     = "8.0"
}

variable "db_password" {
  description = "Password of the database root user"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8 && length(var.db_password) <= 32
    error_message = "db_password must be 8-32 characters long."
  }
}

#+------------------------------------------------+
#|                   STORAGE                      |
#+------------------------------------------------+
variable "volume_size" {
  description = "Storage size in GB (multiple of 10)"
  type        = number
  default     = 40

  validation {
    condition     = var.volume_size >= 40 && var.volume_size <= 4000 && var.volume_size % 10 == 0
    error_message = "volume_size must be 40-4000 GB and a multiple of 10."
  }
}

variable "volume_type" {
  description = "Storage type (IECSSD for IEC edge zones)"
  type        = string
  default     = "IECSSD"

  validation {
    condition     = contains(["IECSSD", "CLOUDSSD", "ESSD", "ULTRAHIGH", "COMMON"], var.volume_type)
    error_message = "volume_type must be IECSSD, CLOUDSSD, ESSD, ULTRAHIGH or COMMON."
  }
}

#+------------------------------------------------+
#|                  NETWORKING                    |
#+------------------------------------------------+
variable "availability_zone" {
  description = "Availability zone of the instance (az[0] / the IEC edge zone)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet (the data subnet)"
  type        = string
}

variable "security_group_id" {
  description = "ID of the database security group"
  type        = string
}

#+------------------------------------------------+
#|            PUBLIC IP (OPTIONAL)                |
#+------------------------------------------------+
variable "eip" {
  description = <<-EOT
    OPTIONAL. Set only if you want to bind a public IP to the RDS instance.
    Leave null (default) to keep the database private.
  EOT
  type = object({
    eip_type              = string
    bandwidth_name        = string
    bandwidth_size        = number
    bandwidth_share_type  = optional(string, "PER")
    bandwidth_charge_mode = optional(string, "traffic")
  })
  default = null

  validation {
    condition     = var.eip == null ? true : (var.eip.bandwidth_size >= 1 && var.eip.bandwidth_size <= 2000)
    error_message = "eip.bandwidth_size must be between 1 and 2000 Mbit/s."
  }

  validation {
    condition     = var.eip == null ? true : contains(["PER", "WHOLE"], var.eip.bandwidth_share_type)
    error_message = "eip.bandwidth_share_type must be PER or WHOLE."
  }

  validation {
    condition     = var.eip == null ? true : contains(["traffic", "bandwidth"], var.eip.bandwidth_charge_mode)
    error_message = "eip.bandwidth_charge_mode must be traffic or bandwidth."
  }
}
