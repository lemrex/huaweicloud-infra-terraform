output "rds_id" {
  description = "ID of the RDS instance"
  value       = huaweicloud_rds_instance.rds.id
}

output "private_ips" {
  description = "Private IP addresses of the RDS instance"
  value       = huaweicloud_rds_instance.rds.private_ips
}

output "public_ip" {
  description = "Public IP bound to the RDS instance, or null if none"
  value       = try(huaweicloud_vpc_eip.rds[0].address, null)
}
