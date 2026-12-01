output "ecs_id" {
  description = "ID of the ECS instance"
  value       = huaweicloud_compute_instance.ecs.id
}

output "private_ip" {
  description = "Private IPv4 address of the ECS instance"
  value       = huaweicloud_compute_instance.ecs.network[0].fixed_ip_v4
}

output "public_ip" {
  description = "Public IP of the ECS instance, or null if no EIP"
  value       = var.bind_eip ? var.eip_address : null
}
