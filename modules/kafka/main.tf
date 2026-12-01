#+------------------------------------------------+
#|              DMS KAFKA INSTANCE                |
#+------------------------------------------------+
resource "huaweicloud_dms_kafka_instance" "kafka" {
  name           = var.kafka_name
  engine_version = var.engine_version
  charging_mode  = var.charging_mode

  # Flavor and storage (e.g. c6.2u4g.single x 1, Ultra-high I/O 100 GB)
  flavor_id         = var.flavor_id
  broker_num        = var.broker_num
  storage_spec_code = var.storage_spec_code
  storage_space     = var.storage_space

  # Networking
  availability_zones = var.availability_zones
  vpc_id             = var.vpc_id
  network_id         = var.subnet_id
  security_group_id  = var.security_group_id

  # Optional SASL/SSL access
  ssl_enable  = var.ssl_enable
  access_user = var.ssl_enable ? var.access_user : null
  password    = var.ssl_enable ? var.access_password : null

  tags = var.tags
}
