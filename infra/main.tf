#+------------------------------------------------+
#|             AVAILABILITY ZONES                 |
#+------------------------------------------------+
data "huaweicloud_availability_zones" "available" {}

locals {
  az_names = data.huaweicloud_availability_zones.available.names

  # az[0]: compute, data and network subnets, the partition and the node pool.
  primary_az = local.az_names[0]

  # central: the CCE cluster control plane. Any AZ except az[0].
  central_az = coalesce(var.central_availability_zone, local.az_names[1])

  # Shared by RDS and Kafka
  data_sg_id = module.security_group["data"].id

  # Every EIP in the stack. Only the CCE API server uses regional BGP;
  # all others use the edge-zone line. RDS/ECS EIPs are optional.
  eips = merge(
    {
      cce = {
        eip_type              = var.cluster_eip_type
        bandwidth_name        = var.cluster_bandwidth_name
        bandwidth_size        = var.cluster_bandwidth_size
        bandwidth_share_type  = var.cluster_bandwidth_share_type
        bandwidth_charge_mode = var.cluster_bandwidth_charge_mode
        tags                  = var.cluster_tags
      }
      elb = {
        eip_type              = var.edge_eip_type
        bandwidth_name        = var.elb_bandwidth_name
        bandwidth_size        = var.elb_bandwidth_size
        bandwidth_share_type  = var.elb_bandwidth_share_type
        bandwidth_charge_mode = var.elb_bandwidth_charge_mode
        tags                  = {}
      }
      as_elb = {
        eip_type              = var.edge_eip_type
        bandwidth_name        = var.as_elb_bandwidth_name
        bandwidth_size        = var.as_elb_bandwidth_size
        bandwidth_share_type  = "PER"
        bandwidth_charge_mode = "traffic"
        tags                  = {}
      }
      nat = {
        eip_type              = var.edge_eip_type
        bandwidth_name        = var.nat_bandwidth_name
        bandwidth_size        = var.nat_bandwidth_size
        bandwidth_share_type  = "PER"
        bandwidth_charge_mode = "traffic"
        tags                  = {}
      }
    },
    var.rds_eip_bandwidth_size == null ? {} : {
      rds = {
        eip_type              = var.edge_eip_type
        bandwidth_name        = "bandwidth-${var.rds_name}"
        bandwidth_size        = var.rds_eip_bandwidth_size
        bandwidth_share_type  = "PER"
        bandwidth_charge_mode = "traffic"
        tags                  = {}
      }
    },
    var.ecs_eip_bandwidth_size == null ? {} : {
      ecs = {
        eip_type              = var.edge_eip_type
        bandwidth_name        = "bandwidth-${var.ecs_name}"
        bandwidth_size        = var.ecs_eip_bandwidth_size
        bandwidth_share_type  = "PER"
        bandwidth_charge_mode = "traffic"
        tags                  = {}
      }
    },
  )

  # Security groups: data tier (RDS, Kafka), ECS and the auto scaling instances.
  security_groups = {
    data = {
      name        = var.data_security_group_name
      description = "Data tier (RDS, Kafka) - access from inside the VPC"
      rules = [
        for name, p in var.data_security_group_ports : {
          direction        = "ingress"
          protocol         = "tcp"
          port_range_min   = p.port_min
          port_range_max   = p.port_max
          remote_ip_prefix = var.vpc_cidr
        }
      ]
    }
    as = {
      name        = var.as_security_group_name
      description = "Auto scaling instances behind the AS load balancer"
      rules = [
        for r in var.as_ingress_rules : {
          direction        = "ingress"
          protocol         = r.protocol
          port_range_min   = r.port_min
          port_range_max   = r.port_max
          remote_ip_prefix = r.remote_ip_prefix
        }
      ]
    }
    ecs = {
      name        = var.ecs_security_group_name
      description = "ECS instance"
      rules = [
        for r in var.ecs_ingress_rules : {
          direction        = "ingress"
          protocol         = r.protocol
          port_range_min   = r.port_min
          port_range_max   = r.port_max
          remote_ip_prefix = r.remote_ip_prefix
        }
      ]
    }
  }

  subnets = {
    for key, subnet in var.subnets : key => merge(subnet, {
      availability_zone = key == "central" ? local.central_az : local.primary_az
    })
  }
}

#+------------------------------------------------+
#|                     VPC                        |
#+------------------------------------------------+
module "vpc" {
  source = "../modules/vpc"

  vpc_name = var.vpc_name
  vpc_cidr = var.vpc_cidr
}

#+------------------------------------------------+
#|                   SUBNETS                      |
#+------------------------------------------------+
module "subnet" {
  source = "../modules/subnet"

  vpc_id  = module.vpc.vpc_id
  subnets = local.subnets
}

#+------------------------------------------------+
#|                     EIPs                       |
#+------------------------------------------------+
module "eip" {
  source   = "../modules/eip"
  for_each = local.eips

  eip_type              = each.value.eip_type
  bandwidth_name        = each.value.bandwidth_name
  bandwidth_size        = each.value.bandwidth_size
  bandwidth_share_type  = each.value.bandwidth_share_type
  bandwidth_charge_mode = each.value.bandwidth_charge_mode
  tags                  = each.value.tags
}

#+------------------------------------------------+
#|                 NAT GATEWAY                    |
#+------------------------------------------------+
module "nat" {
  source = "../modules/nat"

  nat_name  = var.nat_gateway_name
  spec      = var.nat_gateway_spec
  vpc_id    = module.vpc.vpc_id
  subnet_id = module.subnet.subnet_ids[var.nat_gateway_subnet_key]
  eip_id    = module.eip["nat"].id

  # Outbound internet for these subnets (one SNAT rule each)
  snat_subnet_ids = { for k in var.nat_snat_subnet_keys : k => module.subnet.subnet_ids[k] }
}

#+------------------------------------------------+
#|               SECURITY GROUPS                  |
#+------------------------------------------------+
module "security_group" {
  source   = "../modules/security-group"
  for_each = local.security_groups

  name        = each.value.name
  description = each.value.description
  rules       = each.value.rules
}

#+------------------------------------------------+
#|                  CLUSTER                       |
#+------------------------------------------------+
module "cce" {
  source = "../modules/cce"

  # Cluster networking -> central subnet
  vpc_id         = module.vpc.vpc_id
  subnet_id      = module.subnet.subnet_ids["central"]
  ipv4_subnet_id = module.subnet.subnet_ipv4_ids["central"]

  # Cluster API server public IP (regional BGP)
  eip_address = module.eip["cce"].address

  # Cluster
  cce_cluster_name   = var.cce_cluster_name
  cce_cluster_flavor = var.cce_cluster_flavor

  container_network_type       = var.cce_container_network_type
  enable_distribute_management = var.cce_enable_distribute_management
  partition_category           = var.cce_partition_category

  # Partition -> az[0], compute subnet
  iec_availability_zone          = local.primary_az
  iec_partition_border_group     = var.iec_partition_border_group
  partition_subnet_id            = module.subnet.subnet_ids["compute"]
  partition_container_subnet_ids = [module.subnet.subnet_ipv4_ids["compute"]]

  # Node pool -> az[0] (via iec_availability_zone)
  node_pool_name = var.node_pool_name
  node_flavor    = var.node_flavor
  node_os        = var.node_os
  node_password  = var.node_password
  min_node_count = var.node_min_count
  max_node_count = var.node_max_count

  node_pool_type           = var.node_pool_type
  initial_node_count       = var.node_initial_count
  scale_enable             = var.node_scale_enable
  scale_down_cooldown_time = var.node_scale_down_cooldown_time
  node_pool_priority       = var.node_pool_priority
  root_volume_size         = var.node_root_volume_size
  root_volume_type         = var.node_root_volume_type
  data_volume_size         = var.node_data_volume_size
  data_volume_type         = var.node_data_volume_type
}

#+------------------------------------------------+
#|                  DATABASE (RDS)                |
#+------------------------------------------------+
module "rds" {
  source = "../modules/rds"

  rds_name    = var.rds_name
  rds_flavor  = var.rds_flavor
  volume_size = var.rds_volume_size
  db_password = var.db_password

  charging_mode = var.rds_charging_mode
  db_type       = var.rds_db_type
  db_version    = var.rds_db_version
  volume_type   = var.rds_volume_type

  # az[0], data subnet
  availability_zone = local.primary_az
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.subnet.subnet_ids["data"]
  security_group_id = local.data_sg_id

  # OPTIONAL public IP; null rds_eip_bandwidth_size = private only
  bind_eip    = var.rds_eip_bandwidth_size != null
  eip_address = try(module.eip["rds"].address, null)
}

#+------------------------------------------------+
#|                  CACHE (REDIS)                 |
#+------------------------------------------------+
module "redis" {
  source = "../modules/redis"

  redis_name   = var.redis_name
  redis_flavor = var.redis_flavor
  capacity     = var.redis_capacity
  password     = var.redis_password

  engine         = var.redis_engine
  engine_version = var.redis_engine_version
  charging_mode  = var.redis_charging_mode

  # az[0], data subnet (DCS Redis does not use security groups)
  availability_zones = [local.primary_az]
  vpc_id             = module.vpc.vpc_id
  subnet_id          = module.subnet.subnet_ids["data"]
}

#+------------------------------------------------+
#|                  LOAD BALANCER                 |
#+------------------------------------------------+
module "elb" {
  source = "../modules/elb"

  elb_name = var.elb_name
  eip_id   = module.eip["elb"].id

  autoscaling_enabled = var.elb_autoscaling_enabled
  l4_flavor_id        = var.elb_l4_flavor_id
  l7_flavor_id        = var.elb_l7_flavor_id

  # az[0], network subnet
  availability_zone = [local.primary_az]
  vpc_id            = module.vpc.vpc_id
  ipv4_subnet_id    = module.subnet.subnet_ipv4_ids["network"]

  # Network (L4) + Application (L7) flavors, preferring the edge site's flavors
  flavor_public_border_group = var.iec_partition_border_group
}

#+------------------------------------------------+
#|                  ECS INSTANCE                  |
#+------------------------------------------------+
module "ecs" {
  source = "../modules/ecs"

  ecs_name       = var.ecs_name
  flavor_id      = var.ecs_flavor
  image_name     = var.ecs_image_name
  admin_password = var.ecs_admin_password

  charging_mode               = var.ecs_charging_mode
  system_disk_type            = var.ecs_system_disk_type
  system_disk_size            = var.ecs_system_disk_size
  data_disks                  = var.ecs_data_disks
  delete_disks_on_termination = var.ecs_delete_disks_on_termination

  # Local (edge) zone az[0], compute subnet, ECS security group
  availability_zone  = local.primary_az
  subnet_id          = module.subnet.subnet_ids["compute"]
  security_group_ids = [module.security_group["ecs"].id]

  # OPTIONAL public IP; null ecs_eip_bandwidth_size = private only
  bind_eip    = var.ecs_eip_bandwidth_size != null
  eip_address = try(module.eip["ecs"].address, null)
}

#+------------------------------------------------+
#|              OBJECT STORAGE (OBS)              |
#+------------------------------------------------+
module "obs" {
  source = "../modules/obs"

  bucket_name   = var.obs_bucket_name
  edge_location = var.obs_edge_location

  storage_class = var.obs_storage_class
  acl           = var.obs_acl
  versioning    = var.obs_versioning
  force_destroy = var.obs_force_destroy
  encryption    = var.obs_encryption
  sse_algorithm = var.obs_sse_algorithm
  kms_key_id    = var.obs_kms_key_id
}

#+------------------------------------------------+
#|                  KAFKA (DMS)                   |
#+------------------------------------------------+
module "kafka" {
  source = "../modules/kafka"

  kafka_name        = var.kafka_name
  flavor_id         = var.kafka_flavor_id
  broker_num        = var.kafka_broker_num
  storage_spec_code = var.kafka_storage_spec_code
  storage_space     = var.kafka_storage_space
  engine_version    = var.kafka_engine_version

  charging_mode   = var.kafka_charging_mode
  ssl_enable      = var.kafka_ssl_enable
  access_user     = var.kafka_access_user
  access_password = var.kafka_access_password

  # az[0], data subnet, data-tier security group
  availability_zones = [local.primary_az]
  vpc_id             = module.vpc.vpc_id
  subnet_id          = module.subnet.subnet_ids["data"]
  security_group_id  = local.data_sg_id
}

#+------------------------------------------------+
#|      AUTO SCALING: dedicated load balancer     |
#+------------------------------------------------+
# Separate from module "elb". Local zone az[0], network subnet.
module "as_elb" {
  source = "../modules/elb"

  elb_name = var.as_elb_name
  eip_id   = module.eip["as_elb"].id

  availability_zone          = [local.primary_az]
  vpc_id                     = module.vpc.vpc_id
  ipv4_subnet_id             = module.subnet.subnet_ipv4_ids["network"]
  autoscaling_enabled        = var.elb_autoscaling_enabled
  flavor_public_border_group = var.iec_partition_border_group
}

module "as_listener" {
  source = "../modules/elb-listener"

  loadbalancer_id   = module.as_elb.elb_id
  listener_name     = "${var.as_name}-listener"
  pool_name         = "${var.as_name}-pool"
  listener_protocol = var.as_listener_protocol
  listener_port     = var.as_listener_port
  backend_port      = var.as_backend_port

  health_check_protocol = var.as_health_check_protocol
  health_check_path     = var.as_health_check_path
}

#+------------------------------------------------+
#|              AUTO SCALING GROUP                |
#+------------------------------------------------+
# Local zone az[0], compute subnet, registers instances in the AS ELB pool.
module "autoscaling" {
  source = "../modules/autoscaling"

  name           = var.as_name
  flavor_id      = var.as_flavor
  image_name     = var.as_image_name
  key_pair       = var.as_key_pair
  admin_password = var.as_admin_password

  system_disk_type = var.as_system_disk_type
  system_disk_size = var.as_system_disk_size

  min_instances     = var.as_min_instances
  max_instances     = var.as_max_instances
  desired_instances = var.as_desired_instances
  cpu_scaling       = var.as_cpu_scaling
  force_delete      = var.as_force_delete

  vpc_id             = module.vpc.vpc_id
  subnet_id          = module.subnet.subnet_ids["compute"]
  availability_zones = [local.primary_az]
  security_group_ids = [module.security_group["as"].id]

  lb_pools = [
    {
      pool_id = module.as_listener.pool_id
      port    = module.as_listener.backend_port
    },
  ]
}

#+------------------------------------------------+
#|                   CHECKS                       |
#+------------------------------------------------+
# Warns (does not block) if az[0] does not belong to the configured IEC border
# group, which would mean the partition and node pool land in the wrong zone.
check "primary_az_matches_border_group" {
  assert {
    condition     = startswith(local.primary_az, var.iec_partition_border_group)
    error_message = "az[0] is \"${local.primary_az}\", which is not in IEC border group \"${var.iec_partition_border_group}\". The partition and node pool may be placed in the wrong zone."
  }
}
