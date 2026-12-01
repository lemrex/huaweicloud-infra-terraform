output "redis_id" {
  description = "ID of the DCS Redis instance"
  value       = huaweicloud_dcs_instance.redis.id
}

output "private_ip" {
  description = "Private IP address of the Redis instance"
  value       = huaweicloud_dcs_instance.redis.private_ip
}

output "port" {
  description = "Port of the Redis instance"
  value       = huaweicloud_dcs_instance.redis.port
}

output "domain_name" {
  description = "Domain name of the Redis instance"
  value       = huaweicloud_dcs_instance.redis.domain_name
}
