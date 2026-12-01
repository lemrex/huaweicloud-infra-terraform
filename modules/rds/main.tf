#+------------------------------------------------+
#|                 RDS INSTANCE                   |
#+------------------------------------------------+
resource "huaweicloud_rds_instance" "rds" {
  name              = var.rds_name
  charging_mode     = var.charging_mode
  availability_zone = [var.availability_zone]
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  flavor            = var.rds_flavor

  db {
    type     = var.db_type
    version  = var.db_version
    password = var.db_password
  }

  volume {
    size = var.volume_size
    type = var.volume_type
  }
}

#+------------------------------------------------+
#|      PUBLIC IP (OPTIONAL - off by default)     |
#+------------------------------------------------+
# Only when bind_eip = true. The EIP itself comes from the eip module. Use this
# ONLY if the RDS instance must be reachable from the internet.

# Querying the private network port of the RDS DB instance
data "huaweicloud_networking_port" "rds_port" {
  count = var.bind_eip ? 1 : 0

  network_id = var.subnet_id
  fixed_ip   = huaweicloud_rds_instance.rds.private_ips[0]
}

# Binding the EIP to the RDS port
resource "huaweicloud_vpc_eip_associate" "rds" {
  count = var.bind_eip ? 1 : 0

  public_ip = var.eip_address
  port_id   = data.huaweicloud_networking_port.rds_port[0].id
}
