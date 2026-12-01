#+------------------------------------------------+
#|                  INSTANCE                      |
#+------------------------------------------------+
variable "redis_name" {
  description = "Name of the DCS Redis instance"
  type        = string
}

variable "redis_flavor" {
  description = "DCS flavor (e.g. redis.proxy.xu1.large.4)"
  type        = string
}

variable "capacity" {
  description = "Cache capacity in GB. Must match the flavor."
  type        = number

  validation {
    condition     = var.capacity > 0
    error_message = "capacity must be greater than 0."
  }
}

variable "engine" {
  description = "Cache engine"
  type        = string
  default     = "Redis"

  validation {
    condition     = contains(["Redis", "Memcached"], var.engine)
    error_message = "engine must be Redis or Memcached."
  }
}

variable "engine_version" {
  description = "Redis version"
  type        = string
  default     = "6.0"

  validation {
    condition     = contains(["4.0", "5.0", "6.0", "7.0"], var.engine_version)
    error_message = "engine_version must be 4.0, 5.0, 6.0 or 7.0."
  }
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

variable "password" {
  description = "Redis password. Leave null for password-free access."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.password == null ? true : (length(var.password) >= 8 && length(var.password) <= 64)
    error_message = "password must be 8-64 characters long."
  }
}

#+------------------------------------------------+
#|                  NETWORKING                    |
#+------------------------------------------------+
variable "availability_zones" {
  description = "Availability zones for the instance (az[0] / the IEC edge zone)"
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) > 0
    error_message = "At least one availability zone is required."
  }
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet (the data subnet)"
  type        = string
}
