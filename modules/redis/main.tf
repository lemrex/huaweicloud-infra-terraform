#+------------------------------------------------+
#|              DCS REDIS INSTANCE                |
#+------------------------------------------------+
resource "huaweicloud_dcs_instance" "redis" {
  name               = var.redis_name
  engine             = var.engine
  engine_version     = var.engine_version
  flavor             = var.redis_flavor
  capacity           = var.capacity
  charging_mode      = var.charging_mode
  availability_zones = var.availability_zones
  vpc_id             = var.vpc_id
  subnet_id          = var.subnet_id
  password           = var.password
}
