variable "eip_type" {
  description = "EIP line type (e.g. 5_bgp, or an edge line such as 5_bgp-af-south-1-los1a)"
  type        = string
}

variable "bandwidth_name" {
  description = "Name of the EIP bandwidth"
  type        = string
}

variable "bandwidth_size" {
  description = "Bandwidth size in Mbit/s"
  type        = number

  validation {
    condition     = var.bandwidth_size >= 1 && var.bandwidth_size <= 2000
    error_message = "bandwidth_size must be between 1 and 2000 Mbit/s."
  }
}

variable "bandwidth_share_type" {
  description = "Bandwidth share type"
  type        = string
  default     = "PER"

  validation {
    condition     = contains(["PER", "WHOLE"], var.bandwidth_share_type)
    error_message = "bandwidth_share_type must be PER or WHOLE."
  }
}

variable "bandwidth_charge_mode" {
  description = "Bandwidth charge mode"
  type        = string
  default     = "traffic"

  validation {
    condition     = contains(["traffic", "bandwidth"], var.bandwidth_charge_mode)
    error_message = "bandwidth_charge_mode must be traffic or bandwidth."
  }
}

variable "tags" {
  description = "Tags applied to the EIP"
  type        = map(string)
  default     = {}
}
