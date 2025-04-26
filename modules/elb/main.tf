resource "huaweicloud_vpc_eip" "dedicated" {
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


resource "huaweicloud_elb_loadbalancer" "basic" {
  name              = var.elb_name
  cross_vpc_backend = true
  ipv4_eip_id = huaweicloud_vpc_eip.dedicated.id
  vpc_id         = var.vpc_id
  ipv4_subnet_id = var.ipv4_subnet_id
  availability_zone = var.availability_zone
  autoscaling_enabled = "true"


}

