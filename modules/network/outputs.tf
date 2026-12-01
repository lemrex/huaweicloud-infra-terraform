output "vpc_id" {
  description = "ID of the VPC"
  value       = huaweicloud_vpc.networking.id
}

output "subnet_ids" {
  description = "Subnet (network) IDs, keyed by subnet key"
  value       = { for k, s in huaweicloud_vpc_subnet.networking : k => s.id }
}

output "subnet_ipv4_ids" {
  description = "Subnet IPv4 subnet IDs, keyed by subnet key"
  value       = { for k, s in huaweicloud_vpc_subnet.networking : k => s.ipv4_subnet_id }
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway, or null if not created"
  value       = try(huaweicloud_nat_gateway.networking[0].id, null)
}

output "nat_eip_address" {
  description = "Public IP of the NAT gateway, or null if not created"
  value       = try(huaweicloud_vpc_eip.nat[0].address, null)
}

output "security_group_ids" {
  description = "Security group IDs, keyed by name"
  value       = { for k, sg in huaweicloud_networking_secgroup.networking : k => sg.id }
}
