#+------------------------------------------------+
#|                  INSTANCE                      |
#+------------------------------------------------+
variable "ecs_name" {
  description = "Name of the ECS instance (1-64 chars: letters, digits, _ - .)"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]{1,64}$", var.ecs_name))
    error_message = "ecs_name must be 1-64 characters: letters, digits, underscores, hyphens or periods."
  }
}

variable "flavor_id" {
  description = "ECS flavor (must be available in the chosen availability zone)"
  type        = string
}

variable "image_id" {
  description = "Image ID. Set exactly one of image_id or image_name."
  type        = string
  default     = null
}

variable "image_name" {
  description = "Image name (e.g. \"Ubuntu 22.04 server 64bit\"). Set exactly one of image_id or image_name."
  type        = string
  default     = null

  validation {
    condition     = (var.image_id == null) != (var.image_name == null)
    error_message = "Set exactly one of image_id or image_name."
  }
}

variable "charging_mode" {
  description = "Billing mode of the instance"
  type        = string
  default     = "postPaid"

  validation {
    condition     = contains(["postPaid", "prePaid", "spot"], var.charging_mode)
    error_message = "charging_mode must be postPaid, prePaid or spot."
  }
}

#+------------------------------------------------+
#|                   LOGIN                        |
#+------------------------------------------------+
variable "admin_password" {
  description = "Admin password. Set this or key_pair."
  type        = string
  default     = null
  sensitive   = true
}

variable "key_pair" {
  description = "Name of an existing SSH key pair. Set this or admin_password."
  type        = string
  default     = null

  validation {
    condition     = var.key_pair != null || var.admin_password != null
    error_message = "Set at least one of key_pair or admin_password, otherwise the instance cannot be logged into."
  }
}

variable "user_data" {
  description = "Cloud-init user data (plain text or base64)"
  type        = string
  default     = null
}

#+------------------------------------------------+
#|                   DISKS                        |
#+------------------------------------------------+
variable "system_disk_type" {
  description = "System disk type (must be available in the chosen AZ)"
  type        = string
  default     = "GPSSD"

  validation {
    condition     = contains(["GPSSD", "SSD", "GPSSD", "ESSD", "GPSSD2", "ESSD2"], var.system_disk_type)
    error_message = "system_disk_type must be GPSSD, SSD, GPSSD, ESSD, GPSSD2 or ESSD2."
  }
}

variable "system_disk_size" {
  description = "System disk size in GB"
  type        = number
  default     = 40

  validation {
    condition     = var.system_disk_size >= 1 && var.system_disk_size <= 1024
    error_message = "system_disk_size must be between 1 and 1024 GB."
  }
}

variable "data_disks" {
  description = "Data disks to create with the instance"
  type = list(object({
    type = string
    size = number
  }))
  default = []

  validation {
    condition     = alltrue([for d in var.data_disks : d.size >= 10 && d.size <= 32768])
    error_message = "Each data disk size must be between 10 and 32768 GB."
  }
}

variable "delete_disks_on_termination" {
  description = "Delete data disks when the instance is destroyed (postPaid only)"
  type        = bool
  default     = false
}

#+------------------------------------------------+
#|                  NETWORKING                    |
#+------------------------------------------------+
variable "availability_zone" {
  description = "Availability zone of the instance (the local/edge zone, az[0])"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet the instance is attached to"
  type        = string
}

variable "fixed_ip" {
  description = "Fixed private IPv4 address. Null assigns one automatically."
  type        = string
  default     = null
}

variable "security_group_ids" {
  description = "Security group IDs attached to the instance"
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) > 0
    error_message = "At least one security group ID is required."
  }
}

variable "eip" {
  description = "Public IP for the instance. Leave null for no public IP."
  type = object({
    eip_type              = string
    bandwidth_name        = string
    bandwidth_size        = number
    bandwidth_share_type  = optional(string, "PER")
    bandwidth_charge_mode = optional(string, "traffic")
  })
  default = null

  validation {
    condition     = var.eip == null ? true : contains(["PER", "WHOLE"], var.eip.bandwidth_share_type)
    error_message = "eip.bandwidth_share_type must be PER or WHOLE."
  }

  validation {
    condition     = var.eip == null ? true : contains(["traffic", "bandwidth"], var.eip.bandwidth_charge_mode)
    error_message = "eip.bandwidth_charge_mode must be traffic or bandwidth."
  }
}

variable "tags" {
  description = "Tags applied to the instance and its EIP"
  type        = map(string)
  default     = {}
}
