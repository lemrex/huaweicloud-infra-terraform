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

variable "password" {
  description = "password for nodes in the node pool"
}

variable "pool_name"{
  description = "node pool name"
}

variable "cluster_os" {
  description = "os image for nodes"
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
variable "flavor_id" {}

variable "initial_node_count" {}
variable "min_node_count" {}
variable "max_node_count" {}
variable "scale_down_cooldown_time" {}

variable "elb_id" {
  
}

