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
# Only created when var.eip is set. Use this ONLY if the RDS instance must be
# reachable from the internet; leave var.eip = null to keep it private.

# Creating the EIP
resource "huaweicloud_vpc_eip" "rds" {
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
}

# Querying the private network port of the RDS DB instance
data "huaweicloud_networking_port" "rds_port" {
  count = var.eip == null ? 0 : 1

  network_id = var.subnet_id
  fixed_ip   = huaweicloud_rds_instance.rds.private_ips[0]
}

# Binding the EIP to the RDS port
resource "huaweicloud_vpc_eip_associate" "rds" {
  count = var.eip == null ? 0 : 1

  public_ip = huaweicloud_vpc_eip.rds[0].address
  port_id   = data.huaweicloud_networking_port.rds_port[0].id
}
