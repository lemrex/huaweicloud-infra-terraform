output "listener_id" {
  description = "ID of the listener"
  value       = huaweicloud_elb_listener.listener.id
}

output "pool_id" {
  description = "ID of the backend server group"
  value       = huaweicloud_elb_pool.pool.id
}

output "backend_port" {
  description = "Backend server port"
  value       = var.backend_port
}
