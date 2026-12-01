output "nat_gateway_id" {
  description = "ID of the NAT gateway"
  value       = huaweicloud_nat_gateway.nat.id
}

output "snat_subnet_keys" {
  description = "Subnets with an SNAT rule"
  value       = keys(huaweicloud_nat_snat_rule.snat)
}
