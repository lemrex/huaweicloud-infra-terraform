variable "name" {
  description = "Name of the security group"
  type        = string
}

variable "description" {
  description = "Description of the security group"
  type        = string
  default     = ""
}

variable "rules" {
  description = "Security group rules"
  type = list(object({
    direction        = string
    protocol         = optional(string, "tcp")
    ethertype        = optional(string, "IPv4")
    port_range_min   = optional(number)
    port_range_max   = optional(number)
    remote_ip_prefix = optional(string, "0.0.0.0/0")
  }))
  default = []

  validation {
    condition     = alltrue([for r in var.rules : contains(["ingress", "egress"], r.direction)])
    error_message = "Rule direction must be ingress or egress."
  }
}
