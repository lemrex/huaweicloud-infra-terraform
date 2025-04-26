resource "huaweicloud_rds_instance" "instance" {
  name              = var.rds_name
  flavor            = var.rds_flavor
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  availability_zone = [var.availability_zone]

  db {
    type     = "PostgreSQL"
    version  = var.db_version
    password = var.db_password
  }

  volume {
    type = "CLOUDSSD"
    size = var.volume_size
  }

  backup_strategy {
    start_time = var.backup_start_time
    keep_days  = var.backup_keep_days
  }
}

# Creating EIP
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

# Querying the private network port of the RDS DB instance
data "huaweicloud_networking_port" "rds_port" {
  network_id = var.subnet_id
  fixed_ip   = huaweicloud_rds_instance.instance.private_ips[0]
}

# Binding an EIP
resource "huaweicloud_vpc_eip_associate" "associated" {
  public_ip = huaweicloud_vpc_eip.dedicated.address
  port_id   = data.huaweicloud_networking_port.rds_port.id
}


# resource "huaweicloud_rds_pg_account" "test" {
#   instance_id = huaweicloud_rds_instance.instance.id
#   name        = "app"
#   password    = var.db_password
# }

# resource "huaweicloud_rds_pg_account_privileges" "test2" {
#   instance_id            = huaweicloud_rds_instance.instance.id
#   user_name              = "app2"
#   role_privileges        = ["CREATEDB","REPLICATION","CREATEROLE"]

# }





