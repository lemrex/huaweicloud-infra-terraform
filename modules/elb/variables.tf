variable "elb_name" {
  description = "Name of the load balancer"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the load balancer is created in"
  type        = string
}

variable "ipv4_subnet_id" {
  description = "IPv4 subnet ID of the load balancer's frontend"
  type        = string
}

variable "availability_zone" {
  description = "Availability zones of the load balancer"
  type        = list(string)

  validation {
    condition     = length(var.availability_zone) > 0
    error_message = "At least one availability zone is required."
  }
}

variable "bandwidth_name" {
  description = "Name of the load balancer EIP bandwidth"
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
  description = "EIP type"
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

variable "autoscaling_enabled" {
  description = "Let Huawei Cloud scale the ELB's elastic flavors automatically"
  type        = bool
  default     = true
}

variable "l4_flavor_id" {
  description = "L4 (network) flavor ID. Null = look up automatically."
  type        = string
  default     = null
}

variable "l7_flavor_id" {
  description = "L7 (application) flavor ID. Null = look up automatically."
  type        = string
  default     = null
}

variable "flavor_public_border_group" {
  description = "Preferred public border group when looking up flavors (e.g. the edge site's border group). Null = any."
  type        = string
  default     = null
}
