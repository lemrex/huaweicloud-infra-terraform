# Security Group
resource "huaweicloud_networking_secgroup" "data_nsg" {
  name        = var.security_group_name
  description = "Security group for the VPC"
}

resource "huaweicloud_networking_secgroup_rule" "allow_http" {
  security_group_id = huaweicloud_networking_secgroup.data_nsg.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 80
  port_range_max    = 80
  remote_ip_prefix  = "0.0.0.0/0"
}



