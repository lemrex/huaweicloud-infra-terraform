#+------------------------------------------------+
#|                     VPC                        |
#+------------------------------------------------+
resource "huaweicloud_vpc" "networking" {
  name = var.vpc_name
  cidr = var.vpc_cidr
}

#+------------------------------------------------+
#|                   SUBNETS                      |
#+------------------------------------------------+
resource "huaweicloud_vpc_subnet" "networking" {
  for_each = var.subnets

  name              = each.value.name
  cidr              = each.value.cidr
  gateway_ip        = coalesce(each.value.gateway_ip, cidrhost(each.value.cidr, 1))
  vpc_id            = huaweicloud_vpc.networking.id
  availability_zone = each.value.availability_zone
}

#+------------------------------------------------+
#|              NAT GATEWAY                       |
#+------------------------------------------------+
resource "huaweicloud_vpc_eip" "nat" {
  count = var.nat_gateway == null ? 0 : 1

  publicip {
    type = var.nat_gateway.eip_type
  }

  bandwidth {
    name        = var.nat_gateway.bandwidth_name
    size        = var.nat_gateway.bandwidth_size
    share_type  = var.nat_gateway.bandwidth_share_type
    charge_mode = var.nat_gateway.bandwidth_charge_mode
  }
}

resource "huaweicloud_nat_gateway" "networking" {
  count = var.nat_gateway == null ? 0 : 1

  name      = var.nat_gateway.name
  spec      = var.nat_gateway.spec
  vpc_id    = huaweicloud_vpc.networking.id
  subnet_id = huaweicloud_vpc_subnet.networking[var.nat_gateway.subnet_key].id
}

resource "huaweicloud_nat_snat_rule" "networking" {
  count = var.nat_gateway == null ? 0 : 1

  nat_gateway_id = huaweicloud_nat_gateway.networking[0].id
  floating_ip_id = huaweicloud_vpc_eip.nat[0].id
  subnet_id      = huaweicloud_vpc_subnet.networking[var.nat_gateway.subnet_key].id
}

#+------------------------------------------------+
#|           SECURITY GROUPS (optional)           |
#+------------------------------------------------+
locals {
  security_group_rules = merge([
    for sg_name, sg in var.security_groups : {
      for idx, rule in sg.rules : "${sg_name}-${idx}" => merge(rule, { security_group = sg_name })
    }
  ]...)
}

resource "huaweicloud_networking_secgroup" "networking" {
  for_each = var.security_groups

  name        = each.key
  description = each.value.description
}

resource "huaweicloud_networking_secgroup_rule" "networking" {
  for_each = local.security_group_rules

  security_group_id = huaweicloud_networking_secgroup.networking[each.value.security_group].id
  direction         = each.value.direction
  ethertype         = each.value.ethertype
  protocol          = each.value.protocol
  port_range_min    = each.value.port_range_min
  port_range_max    = each.value.port_range_max
  remote_ip_prefix  = each.value.remote_ip_prefix
}
