#+------------------------------------------------+
#|                  NETWORKING                    |
#+------------------------------------------------+
variable "vpc_id" {
  description = "ID of the VPC the cluster is created in"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet used by the cluster control plane"
  type        = string
}

variable "ipv4_subnet_id" {
  description = "IPv4 subnet ID used for ENI container networking"
  type        = string
}

#+------------------------------------------------+
#|                 CLUSTER EIP                    |
#+------------------------------------------------+
variable "bandwidth_name" {
  description = "Name of the cluster API server EIP bandwidth"
  type        = string
}

variable "bandwidth_size" {
  description = "EIP bandwidth size in Mbit/s"
  type        = number

  validation {
    condition     = var.bandwidth_size >= 1 && var.bandwidth_size <= 2000
    error_message = "bandwidth_size must be between 1 and 2000 Mbit/s."
  }
}

variable "eip_type" {
  description = "EIP type for the cluster API server"
  type        = string
  default     = "5_bgp"
}

variable "bandwidth_share_type" {
  description = "EIP bandwidth share type"
  type        = string
  default     = "PER"

  validation {
    condition     = contains(["PER", "WHOLE"], var.bandwidth_share_type)
    error_message = "bandwidth_share_type must be PER or WHOLE."
  }
}

variable "bandwidth_charge_mode" {
  description = "EIP bandwidth charge mode"
  type        = string
  default     = "traffic"

  validation {
    condition     = contains(["traffic", "bandwidth"], var.bandwidth_charge_mode)
    error_message = "bandwidth_charge_mode must be traffic or bandwidth."
  }
}

variable "tags" {
  description = "Tags applied to the cluster EIP"
  type        = map(string)
  default     = {}
}

#+------------------------------------------------+
#|                   CLUSTER                      |
#+------------------------------------------------+
variable "cce_cluster_name" {
  description = "Name of the CCE cluster"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{3,48}[a-z0-9]$", var.cce_cluster_name))
    error_message = "cce_cluster_name must be 5-50 chars, start with a lowercase letter, and contain only lowercase letters, digits and hyphens."
  }
}

variable "cce_cluster_flavor" {
  description = "CCE cluster flavor"
  type        = string
  default     = "cce.s1.small"
}

variable "container_network_type" {
  description = "Container network type"
  type        = string
  default     = "eni"

  validation {
    condition     = contains(["overlay_l2", "vpc-router", "eni"], var.container_network_type)
    error_message = "container_network_type must be overlay_l2, vpc-router or eni."
  }
}

variable "enable_distribute_management" {
  description = "Enable distributed (IEC partition) management. Required for the partition this module creates."
  type        = bool
  default     = true
}

#+------------------------------------------------+
#|                  PARTITION                     |
#+------------------------------------------------+
variable "iec_availability_zone" {
  description = "IEC availability zone, also used as the partition name"
  type        = string
}

variable "iec_partition_border_group" {
  description = "Public border group of the IEC partition"
  type        = string
}

variable "partition_category" {
  description = "Partition category"
  type        = string
  default     = "HomeZone"

  validation {
    condition     = contains(["Default", "HomeZone", "IES"], var.partition_category)
    error_message = "partition_category must be Default, HomeZone or IES."
  }
}

variable "partition_subnet_id" {
  description = "Subnet ID used by the partition"
  type        = string
}

variable "partition_container_subnet_ids" {
  description = "IPv4 subnet IDs used for containers in the partition"
  type        = list(string)

  validation {
    condition     = length(var.partition_container_subnet_ids) > 0
    error_message = "At least one partition container subnet ID is required."
  }
}

#+------------------------------------------------+
#|                  NODE POOL                     |
#+------------------------------------------------+
variable "node_pool_name" {
  description = "Name of the node pool"
  type        = string
}

variable "node_flavor" {
  description = "Flavor of the worker nodes"
  type        = string
}

variable "node_password" {
  description = "Login password for the worker nodes"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.node_password) >= 8 && length(var.node_password) <= 26
    error_message = "node_password must be 8-26 characters long."
  }
}

variable "node_os" {
  description = "Operating system of the worker nodes"
  type        = string
  default     = "Ubuntu 22.04"
}

variable "node_pool_type" {
  description = "Node pool type"
  type        = string
  default     = "vm"

  validation {
    condition     = contains(["vm", "ElasticBMS", "pm"], var.node_pool_type)
    error_message = "node_pool_type must be vm, ElasticBMS or pm."
  }
}

variable "initial_node_count" {
  description = "Initial number of nodes in the pool"
  type        = number
  default     = 0

  validation {
    condition     = var.initial_node_count >= 0
    error_message = "initial_node_count cannot be negative."
  }
}

variable "scale_enable" {
  description = "Enable autoscaling for the node pool"
  type        = bool
  default     = true
}

variable "min_node_count" {
  description = "Minimum number of nodes when autoscaling"
  type        = number
  default     = 0

  validation {
    condition     = var.min_node_count >= 0
    error_message = "min_node_count cannot be negative."
  }
}

variable "max_node_count" {
  description = "Maximum number of nodes when autoscaling"
  type        = number
  default     = 10

  validation {
    condition     = var.max_node_count >= var.min_node_count
    error_message = "max_node_count must be greater than or equal to min_node_count."
  }
}

variable "scale_down_cooldown_time" {
  description = "Cooldown time (minutes) before scaling down"
  type        = number
  default     = 100
}

variable "node_pool_priority" {
  description = "Node pool priority for autoscaling"
  type        = number
  default     = 1
}

variable "root_volume_size" {
  description = "Root volume size in GB"
  type        = number
  default     = 40

  validation {
    condition     = var.root_volume_size >= 40 && var.root_volume_size <= 1024
    error_message = "root_volume_size must be between 40 and 1024 GB."
  }
}

variable "root_volume_type" {
  description = "Root volume type"
  type        = string
  default     = "GPSSD"

  validation {
    condition     = contains(["SATA", "GPSSD", "SSD", "GPSSD", "ESSD"], var.root_volume_type)
    error_message = "root_volume_type must be SATA, GPSSD, SSD, GPSSD or ESSD."
  }
}

variable "data_volume_size" {
  description = "Data volume size in GB"
  type        = number
  default     = 100

  validation {
    condition     = var.data_volume_size >= 100 && var.data_volume_size <= 32768
    error_message = "data_volume_size must be between 100 and 32768 GB."
  }
}

variable "data_volume_type" {
  description = "Data volume type"
  type        = string
  default     = "GPSSD"

  validation {
    condition     = contains(["SATA", "GPSSD", "SSD", "GPSSD", "ESSD"], var.data_volume_type)
    error_message = "data_volume_type must be SATA, GPSSD, SSD, GPSSD or ESSD."
  }
}
