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
# The EIP itself comes from the eip module.
resource "huaweicloud_compute_eip_associate" "ecs" {
  count = var.bind_eip ? 1 : 0

  public_ip   = var.eip_address
  instance_id = huaweicloud_compute_instance.ecs.id
}
