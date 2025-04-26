resource "huaweicloud_dds_instance" "instance" {
  name               = var.dds_name
  availability_zone  = var.availability_zone
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_network_id
  security_group_id = var.security_group_id
  password          = var.dds_password
  mode              = var.mode

  datastore {
    type           = var.datastore_type
    version        = var.datastore_version
    storage_engine = var.dds_storage_engine
  }

  flavor {
    type      = var.dds_flavor_type
    num       = var.dds_flavor_num
    storage   = var.dds_storage_type
    size      = var.dds_storage_size
    spec_code = var.dds_spec_code
  }
}