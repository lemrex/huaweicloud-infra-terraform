variable "vpc_id" {
  description = "ID of the VPC the subnets belong to"
  type        = string
}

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
