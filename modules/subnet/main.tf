data "huaweicloud_availability_zones" "myaz" {}

resource "huaweicloud_vpc_subnet" "compute_subnet" { 
  name              = var.subnet1_name
  cidr              = var.subnet1_cidr
  gateway_ip        = var.subnet1_gateway_ip
  vpc_id            = var.vpc
  availability_zone = data.huaweicloud_availability_zones.myaz.names[1]
}

resource "huaweicloud_vpc_subnet" "data_subnet" { 
  name              = var.subnet2_name
  cidr              = var.subnet2_cidr
  gateway_ip        = var.subnet2_gateway_ip
  vpc_id            = var.vpc
  availability_zone = data.huaweicloud_availability_zones.myaz.names[1]
}



