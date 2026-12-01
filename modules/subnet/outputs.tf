output "subnet_ids" {
  description = "Subnet (network) IDs, keyed by subnet key"
  value       = { for k, s in huaweicloud_vpc_subnet.subnet : k => s.id }
}

output "subnet_ipv4_ids" {
  description = "IPv4 subnet IDs, keyed by subnet key"
  value       = { for k, s in huaweicloud_vpc_subnet.subnet : k => s.ipv4_subnet_id }
}
