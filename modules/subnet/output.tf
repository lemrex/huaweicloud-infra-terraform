output "compute_subnet_id" {
  value = huaweicloud_vpc_subnet.compute_subnet.id
}


output "data_subnet_id" {
  value = huaweicloud_vpc_subnet.data_subnet.id
}

output "data_ipv4_subnet_network_id"{
  value = huaweicloud_vpc_subnet.data_subnet.ipv4_subnet_id
}


output "ipv4_subnet_id" {
  value = huaweicloud_vpc_subnet.compute_subnet.ipv4_subnet_id
}