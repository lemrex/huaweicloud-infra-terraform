data "huaweicloud_availability_zones" "myaz" {}



# Creating EIP for the k8s Cluster API server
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


# Creating the Cluster
resource "huaweicloud_cce_cluster" "cluster" {
  name                   = var.cce_cluster_name
  flavor_id              = var.cce_cluster_flavor
  vpc_id                 = var.vpc_id
  subnet_id              = var.subnet_id
  eip                    = huaweicloud_vpc_eip.dedicated.address
  container_network_type = "eni"
  eni_subnet_id          = join(",", [
    var.ipv4_subnet_id
  
  ])
}




