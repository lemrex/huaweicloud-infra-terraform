variable "nat_name" {
  description = "Name of the NAT gateway"
  type        = string
}

variable "spec" {
  description = "NAT gateway size: 1 small, 2 medium, 3 large, 4 extra-large"
  type        = string
  default     = "1"

  validation {
    condition     = contains(["1", "2", "3", "4"], var.spec)
    error_message = "spec must be 1 (small), 2 (medium), 3 (large) or 4 (extra-large)."
  }
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet the NAT gateway is attached to"
  type        = string
}

variable "eip_id" {
  description = "ID of the EIP used for SNAT"
  type        = string
}

variable "snat_subnet_ids" {
  description = "Subnets that get outbound internet through the gateway: map of logical name => subnet ID"
  type        = map(string)
}
