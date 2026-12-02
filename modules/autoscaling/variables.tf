#+------------------------------------------------+
#|                  INSTANCES                     |
#+------------------------------------------------+
variable "name" {
  description = "Name of the AS group (also prefixes the configuration, alarms and policies)"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9_-]{1,50}$", var.name))
    error_message = "name must be 1-50 characters: letters, digits, underscores or hyphens."
  }
}

variable "flavor_id" {
  description = "ECS flavor for scaled instances (must exist in the local zone)"
  type        = string
}

variable "image_id" {
  description = "Image ID. Set exactly one of image_id or image_name."
  type        = string
  default     = null
}

variable "image_name" {
  description = "Image name (most recent match is used). Set exactly one of image_id or image_name."
  type        = string
  default     = null

  validation {
    condition     = (var.image_id == null) != (var.image_name == null)
    error_message = "Set exactly one of image_id or image_name."
  }
}

variable "key_pair" {
  description = "Existing SSH key pair name. Set this or admin_password."
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Root password (applied with cloud-init). Set this or key_pair."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.admin_password != null || var.key_pair != null || var.user_data != null
    error_message = "Set key_pair, admin_password or user_data so the instances can be logged into."
  }
}

variable "user_data" {
  description = "Custom base64 user data. Overrides the admin_password cloud-init."
  type        = string
  default     = null
}

variable "system_disk_type" {
  description = "System disk type"
  type        = string
  default     = "GPSSD"

  validation {
    condition     = contains(["SSD", "SAS", "SATA", "GPSSD", "ESSD"], var.system_disk_type)
    error_message = "system_disk_type must be SSD, SAS, SATA, GPSSD or ESSD."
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

variable "charging_mode" {
  description = "Billing mode of scaled instances"
  type        = string
  default     = "postPaid"

  validation {
    condition     = contains(["postPaid", "spot"], var.charging_mode)
    error_message = "charging_mode must be postPaid or spot."
  }
}

#+------------------------------------------------+
#|                    GROUP                       |
#+------------------------------------------------+
variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 1

  validation {
    condition     = var.min_instances >= 0
    error_message = "min_instances cannot be negative."
  }
}

variable "max_instances" {
  description = "Maximum number of instances (up to 300)"
  type        = number
  default     = 4

  validation {
    condition     = var.max_instances >= var.min_instances && var.max_instances <= 300
    error_message = "max_instances must be >= min_instances and <= 300."
  }
}

variable "desired_instances" {
  description = "Desired number of instances (between min and max)"
  type        = number
  default     = 1

  validation {
    condition     = var.desired_instances >= var.min_instances && var.desired_instances <= var.max_instances
    error_message = "desired_instances must be between min_instances and max_instances."
  }
}

variable "cool_down_time" {
  description = "Cooldown in seconds between scaling actions"
  type        = number
  default     = 300
}

variable "health_audit_time" {
  description = "Health check interval in minutes (0 = every 10 seconds, 1, 5, 15, 60, 180)"
  type        = number
  default     = 5

  validation {
    condition     = contains([0, 1, 5, 15, 60, 180], var.health_audit_time)
    error_message = "health_audit_time must be 0, 1, 5, 15, 60 or 180."
  }
}

variable "health_audit_grace_period" {
  description = "Seconds after launch before ELB health checks count (ELB_AUDIT only)"
  type        = number
  default     = 600
}

variable "instance_terminate_policy" {
  description = "Which instances are removed first when scaling in"
  type        = string
  default     = "OLD_CONFIG_OLD_INSTANCE"

  validation {
    condition     = contains(["OLD_CONFIG_OLD_INSTANCE", "OLD_CONFIG_NEW_INSTANCE", "OLD_INSTANCE", "NEW_INSTANCE"], var.instance_terminate_policy)
    error_message = "instance_terminate_policy must be OLD_CONFIG_OLD_INSTANCE, OLD_CONFIG_NEW_INSTANCE, OLD_INSTANCE or NEW_INSTANCE."
  }
}

variable "force_delete" {
  description = "Force-delete the group even if it has instances or is scaling"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to the AS group"
  type        = map(string)
  default     = {}
}

#+------------------------------------------------+
#|                  NETWORKING                    |
#+------------------------------------------------+
variable "vpc_id" {
  description = "ID of the VPC. Changing it recreates the group."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet instances are launched in"
  type        = string
}

variable "availability_zones" {
  description = "AZs instances are launched in (the local/edge zone)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security group IDs for the instances (first one is also set on the group)"
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) > 0
    error_message = "At least one security group ID is required."
  }
}

variable "lb_pools" {
  description = "ELB backend pools to register instances in (up to 6)"
  type = list(object({
    pool_id = string
    port    = number
  }))
  default = []

  validation {
    condition     = length(var.lb_pools) <= 6
    error_message = "An AS group supports at most 6 load balancer pools."
  }
}

#+------------------------------------------------+
#|            CPU SCALING (optional)              |
#+------------------------------------------------+
variable "cpu_scaling" {
  description = "Scale out/in on average CPU. Null = no automatic policies (fixed size)."
  type = object({
    scale_out_threshold = number
    scale_in_threshold  = number
    scale_out_by        = optional(number, 1)
    scale_in_by         = optional(number, 1)
    period              = optional(number, 300)
    evaluation_periods  = optional(number, 1)
  })
  default = null

  validation {
    condition     = var.cpu_scaling == null ? true : var.cpu_scaling.scale_in_threshold < var.cpu_scaling.scale_out_threshold
    error_message = "cpu_scaling.scale_in_threshold must be lower than scale_out_threshold."
  }
}
