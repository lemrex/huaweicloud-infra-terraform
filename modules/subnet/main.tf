#+------------------------------------------------+
#|                   SUBNETS                      |
#+------------------------------------------------+
resource "huaweicloud_vpc_subnet" "subnet" {
  for_each = var.subnets

  name              = each.value.name
  cidr              = each.value.cidr
  gateway_ip        = coalesce(each.value.gateway_ip, cidrhost(each.value.cidr, 1))
  vpc_id            = var.vpc_id
  availability_zone = each.value.availability_zone
}
