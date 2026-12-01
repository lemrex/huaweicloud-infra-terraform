#+------------------------------------------------+
#|                 FLAVOR LOOKUP                  |
#+------------------------------------------------+
# Both an L4 (network) and an L7 (application) flavor are always set. If neither
# is set the platform default is used, which may be L4 only (no application LB).
# With autoscaling, elastic "max" flavors are used (billed by LCU); otherwise fixed.
data "huaweicloud_elb_flavors" "l4" {
  count = var.l4_flavor_id == null ? 1 : 0
  type  = var.autoscaling_enabled ? "L4_elastic_max" : "L4"
}

data "huaweicloud_elb_flavors" "l7" {
  count = var.l7_flavor_id == null ? 1 : 0
  type  = var.autoscaling_enabled ? "L7_elastic_max" : "L7"
}

locals {
  # Prefer flavors sold in the ELB's border group (edge site); fall back to any.
  l4_candidates = var.l4_flavor_id != null ? [] : data.huaweicloud_elb_flavors.l4[0].flavors
  l7_candidates = var.l7_flavor_id != null ? [] : data.huaweicloud_elb_flavors.l7[0].flavors

  l4_flavor_id = coalesce(
    var.l4_flavor_id,
    try([for f in local.l4_candidates : f.id if f.public_border_group == var.flavor_public_border_group][0], null),
    try(local.l4_candidates[0].id, null),
  )

  l7_flavor_id = coalesce(
    var.l7_flavor_id,
    try([for f in local.l7_candidates : f.id if f.public_border_group == var.flavor_public_border_group][0], null),
    try(local.l7_candidates[0].id, null),
  )
}

#+------------------------------------------------+
#|                     EIP                        |
#+------------------------------------------------+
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

#+------------------------------------------------+
#|                LOAD BALANCER                   |
#+------------------------------------------------+
resource "huaweicloud_elb_loadbalancer" "basic" {
  name                = var.elb_name
  cross_vpc_backend   = true
  ipv4_eip_id         = huaweicloud_vpc_eip.dedicated.id
  vpc_id              = var.vpc_id
  ipv4_subnet_id      = var.ipv4_subnet_id
  availability_zone   = var.availability_zone
  autoscaling_enabled = var.autoscaling_enabled

  # Network (L4) + Application (L7)
  l4_flavor_id = local.l4_flavor_id
  l7_flavor_id = local.l7_flavor_id
}
