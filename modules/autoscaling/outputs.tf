output "group_id" {
  description = "ID of the AS group"
  value       = huaweicloud_as_group.group.id
}

output "configuration_id" {
  description = "ID of the AS configuration in use"
  value       = huaweicloud_as_configuration.config.id
}

output "current_instance_number" {
  description = "Current number of instances in the group"
  value       = huaweicloud_as_group.group.current_instance_number
}
