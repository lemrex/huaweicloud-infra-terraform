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

variable "eip_id" {
  description = "ID of the EIP (from the eip module) bound to the load balancer"
  type        = string
}
