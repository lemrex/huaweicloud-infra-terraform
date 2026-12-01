# Creating EIP for the k8s Cluster API server
resource "huaweicloud_vpc_eip" "cluster_bandwidth" {
  publicip {
    type = var.eip_type
  }

  bandwidth {
    name        = var.bandwidth_name
    size        = var.bandwidth_size
    share_type  = var.bandwidth_share_type
    charge_mode = var.bandwidth_charge_mode
  }

  tags = var.tags
}

resource "huaweicloud_cce_cluster" "cluster" {
  name                         = var.cce_cluster_name
  flavor_id                    = var.cce_cluster_flavor
  vpc_id                       = var.vpc_id
  subnet_id                    = var.subnet_id
  eip                          = huaweicloud_vpc_eip.cluster_bandwidth.address
  container_network_type       = var.container_network_type
  enable_distribute_management = var.enable_distribute_management
  eni_subnet_id                = join(",", [var.ipv4_subnet_id])

  lifecycle {
    ignore_changes = [
      eni_subnet_id,
    ]
  }
}

resource "huaweicloud_cce_partition" "homezone" {
  cluster_id           = huaweicloud_cce_cluster.cluster.id
  name                 = var.iec_availability_zone
  category             = var.partition_category
  public_border_group  = var.iec_partition_border_group
  partition_subnet_id  = var.partition_subnet_id
  container_subnet_ids = var.partition_container_subnet_ids
}

resource "huaweicloud_cce_node_pool" "node_pool" {
  cluster_id               = huaweicloud_cce_cluster.cluster.id
  name                     = var.node_pool_name
  os                       = var.node_os
  initial_node_count       = var.initial_node_count
  flavor_id                = var.node_flavor
  availability_zone        = var.iec_availability_zone
  password                 = var.node_password
  scale_enable             = var.scale_enable
  min_node_count           = var.min_node_count
  max_node_count           = var.max_node_count
  scale_down_cooldown_time = var.scale_down_cooldown_time
  priority                 = var.node_pool_priority
  type                     = var.node_pool_type
  partition                = huaweicloud_cce_partition.homezone.id

  root_volume {
    size       = var.root_volume_size
    volumetype = var.root_volume_type
  }

  data_volumes {
    size       = var.data_volume_size
    volumetype = var.data_volume_type
  }

  lifecycle {
    ignore_changes = [
      # CCE adds these to every node pool in a HomeZone (edge) partition:
      #   labels: distribution.io/category, /partition, /publicbordergroup
      #   taint:  distribution.io/category=HomeZone:NoSchedule
      # Without this, every plan tries to remove them and CCE adds them back.
      labels,
      taints,
      # Legacy misspelled argument still present in state; replaced by scale_enable.
      scall_enable,
    ]
  }
}
