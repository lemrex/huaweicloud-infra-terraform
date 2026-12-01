#+------------------------------------------------+
#|                SECURITY GROUP                  |
#+------------------------------------------------+
resource "huaweicloud_networking_secgroup" "sg" {
  name        = var.name
  description = var.description
}

# Rules are keyed by content (not list position), so reordering or adding rules
# never replaces existing ones. Key: <direction>|<protocol>|<min>-<max>|<source>
locals {
  rules = {
    for r in var.rules :
    "${r.direction}|${r.protocol}|${coalesce(r.port_range_min, 0)}-${coalesce(r.port_range_max, 0)}|${r.remote_ip_prefix}" => r
  }
}

resource "huaweicloud_networking_secgroup_rule" "rule" {
  for_each = local.rules

  security_group_id = huaweicloud_networking_secgroup.sg.id
  direction         = each.value.direction
  ethertype         = each.value.ethertype
  protocol          = each.value.protocol
  port_range_min    = each.value.port_range_min
  port_range_max    = each.value.port_range_max
  remote_ip_prefix  = each.value.remote_ip_prefix
}
