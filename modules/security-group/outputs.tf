output "id" {
  description = "ID of the security group"
  value       = huaweicloud_networking_secgroup.sg.id
}

output "name" {
  description = "Name of the security group"
  value       = huaweicloud_networking_secgroup.sg.name
}
