variable "region" {
  default = "af-south-1"
}

variable "vpc_id" {
  description = "vpc ID"
}

variable "subnet_id" {
  description = "subnet ID"
}

variable "ipv4_subnet_id" {
  
}




variable "cce_cluster_name" {
    description = "name of the cluster"
}

variable "cce_cluster_flavor" {
    default = "cce.s1.small"
}

variable "bandwidth_name" {
   description = "bandwidth name"
}

variable "eip_type" {}
variable "bandwidth_share_type" {}

variable "bandwidth_size" {} 
variable "bandwidth_charge_mode" {}

