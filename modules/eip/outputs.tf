output "id" {
  description = "ID of the EIP"
  value       = huaweicloud_vpc_eip.eip.id
}

output "address" {
  description = "Public IP address of the EIP"
  value       = huaweicloud_vpc_eip.eip.address
}
