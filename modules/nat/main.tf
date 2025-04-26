resource "huaweicloud_nat_gateway" "public_nat" {
  name        = var.gateway_name
  spec        = var.gateway_specification
  vpc_id      = var.vpc_id
  subnet_id   = var.network_id
}


# Creating EIP
resource "huaweicloud_vpc_eip" "nat_eip" {
  publicip {
    type = var.eip_type
  }

  bandwidth {
    share_type  = var.bandwidth_share_type
    name        = var.bandwidth_name
    size        = var.bandwidth_size
    charge_mode = var.bandwidth_charge_mode
  }
}


resource "huaweicloud_nat_snat_rule" "snat_compute" {
  nat_gateway_id = huaweicloud_nat_gateway.public_nat.id
  floating_ip_id = huaweicloud_vpc_eip.nat_eip.id
  subnet_id      = var.network_id
}