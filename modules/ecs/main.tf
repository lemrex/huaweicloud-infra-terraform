#+------------------------------------------------+
#|                 ECS INSTANCE                   |
#+------------------------------------------------+
resource "huaweicloud_compute_instance" "ecs" {
  name               = var.ecs_name
  flavor_id          = var.flavor_id
  image_id           = var.image_id
  image_name         = var.image_name
  availability_zone  = var.availability_zone
  security_group_ids = var.security_group_ids
  charging_mode      = var.charging_mode

  admin_pass = var.admin_password
  key_pair   = var.key_pair
  user_data  = var.user_data

  system_disk_type = var.system_disk_type
  system_disk_size = var.system_disk_size

  dynamic "data_disks" {
    for_each = var.data_disks
    content {
      type = data_disks.value.type
      size = data_disks.value.size
    }
  }

  delete_disks_on_termination = var.delete_disks_on_termination
  stop_before_destroy         = true

  network {
    uuid        = var.subnet_id
    fixed_ip_v4 = var.fixed_ip
  }

  tags = var.tags
}

#+------------------------------------------------+
#|             PUBLIC IP (optional)               |
#+------------------------------------------------+
# A separate EIP is used (instead of the instance's eip_type argument) because
# that argument only accepts 5_bgp / 5_sbgp, not edge-zone lines such as
# 5_bgp-af-south-1-los1a.
resource "huaweicloud_vpc_eip" "ecs" {
  count = var.eip == null ? 0 : 1

  publicip {
    type = var.eip.eip_type
  }

  bandwidth {
    name        = var.eip.bandwidth_name
    size        = var.eip.bandwidth_size
    share_type  = var.eip.bandwidth_share_type
    charge_mode = var.eip.bandwidth_charge_mode
  }

  tags = var.tags
}

resource "huaweicloud_compute_eip_associate" "ecs" {
  count = var.eip == null ? 0 : 1

  public_ip   = huaweicloud_vpc_eip.ecs[0].address
  instance_id = huaweicloud_compute_instance.ecs.id
}
