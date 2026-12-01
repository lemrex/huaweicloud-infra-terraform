#+------------------------------------------------+
#|                 NAT GATEWAY                    |
#+------------------------------------------------+
resource "huaweicloud_nat_gateway" "nat" {
  name      = var.nat_name
  spec      = var.spec
  vpc_id    = var.vpc_id
  subnet_id = var.subnet_id
}

# One SNAT rule per subnet (a rule covers a single subnet).
resource "huaweicloud_nat_snat_rule" "snat" {
  for_each = var.snat_subnet_ids

  nat_gateway_id = huaweicloud_nat_gateway.nat.id
  floating_ip_id = var.eip_id
  subnet_id      = each.value
}
