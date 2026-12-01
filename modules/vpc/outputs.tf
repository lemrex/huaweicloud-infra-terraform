output "vpc_id" {
  description = "ID of the VPC"
  value       = huaweicloud_vpc.vpc.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = huaweicloud_vpc.vpc.cidr
}
