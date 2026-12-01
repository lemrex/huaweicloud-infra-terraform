#+------------------------------------------------+
#|                     VPC                        |
#+------------------------------------------------+
variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block, e.g. 10.0.0.0/16."
  }
}

#+------------------------------------------------+
#|                   SUBNETS                      |
#+------------------------------------------------+
variable "subnets" {
  description = <<-EOT
    Subnets to create, keyed by a short logical name (e.g. "compute", "data").
    gateway_ip defaults to the first host address of the CIDR.
  EOT
  type = map(object({
    name              = string
    cidr              = string
    availability_zone = string
    gateway_ip        = optional(string)
  }))

  validation {
    condition     = length(var.subnets) > 0
    error_message = "At least one subnet must be defined."
  }

  validation {
    condition     = alltrue([for s in values(var.subnets) : can(cidrhost(s.cidr, 0))])
    error_message = "Every subnet cidr must be a valid IPv4 CIDR block."
  }
}

#+------------------------------------------------+
#|              NAT GATEWAY (optional)            |
#+------------------------------------------------+
variable "nat_gateway" {
  description = "NAT gateway with an SNAT rule for one subnet. Leave null to skip creating it."
  type = object({
    name                  = string
    subnet_key            = string
    spec                  = optional(string, "1")
    eip_type              = optional(string, "5_bgp")
    bandwidth_name        = string
    bandwidth_size        = optional(number, 5)
    bandwidth_share_type  = optional(string, "PER")
    bandwidth_charge_mode = optional(string, "traffic")
  })
  default = null

  validation {
    condition     = var.nat_gateway == null ? true : contains(keys(var.subnets), var.nat_gateway.subnet_key)
    error_message = "nat_gateway.subnet_key must match a key in var.subnets."
  }

  validation {
    condition     = var.nat_gateway == null ? true : contains(["1", "2", "3", "4"], var.nat_gateway.spec)
    error_message = "nat_gateway.spec must be one of 1 (small), 2 (medium), 3 (large), 4 (extra-large)."
  }

  validation {
    condition     = var.nat_gateway == null ? true : contains(["PER", "WHOLE"], var.nat_gateway.bandwidth_share_type)
    error_message = "nat_gateway.bandwidth_share_type must be PER or WHOLE."
  }

  validation {
    condition     = var.nat_gateway == null ? true : contains(["traffic", "bandwidth"], var.nat_gateway.bandwidth_charge_mode)
    error_message = "nat_gateway.bandwidth_charge_mode must be traffic or bandwidth."
  }
}

#+------------------------------------------------+
#|           SECURITY GROUPS (optional)           |
#+------------------------------------------------+
variable "security_groups" {
  description = "Security groups to create, keyed by name. Empty by default."
  type = map(object({
    description = optional(string, "")
    rules = optional(list(object({
      direction        = string
      protocol         = optional(string, "tcp")
      ethertype        = optional(string, "IPv4")
      port_range_min   = optional(number)
      port_range_max   = optional(number)
      remote_ip_prefix = optional(string, "0.0.0.0/0")
    })), [])
  }))
  default = {}

  validation {
    condition = alltrue(flatten([
      for sg in values(var.security_groups) : [
        for r in sg.rules : contains(["ingress", "egress"], r.direction)
      ]
    ]))
    error_message = "Security group rule direction must be ingress or egress."
  }
}
