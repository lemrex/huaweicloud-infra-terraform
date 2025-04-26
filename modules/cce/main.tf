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

# Creating a nodepool
resource "huaweicloud_cce_node_pool" "node_pool" {
  cluster_id               = huaweicloud_cce_cluster.cluster.id
  name                     = var.pool_name
  os                       = var.cluster_os
  initial_node_count       = var.initial_node_count
  flavor_id                = var.flavor_id
  password                 = var.password
  scall_enable             = true
  min_node_count           = var.min_node_count
  max_node_count           = var.max_node_count
  scale_down_cooldown_time = var.scale_down_cooldown_time
  priority                 = 1
  type                     = "vm"
 

  root_volume {
    size       = 40
    volumetype = "SAS"
  }
  data_volumes {
    size       = 100
    volumetype = "SAS"
  }
}


