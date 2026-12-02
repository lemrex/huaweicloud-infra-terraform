# Values for the infra stage.
# Other secrets are not set here — export them instead:
#   TF_VAR_node_password, TF_VAR_db_password, TF_VAR_ecs_admin_password,
#   TF_VAR_as_admin_password (unless as_key_pair is set),
#   (optional) TF_VAR_redis_password, TF_VAR_kafka_access_password

region = "af-south-1"

# Provider credentials are NOT set here - export TF_VAR_access_key / TF_VAR_secret_key.

#+------------------------------------------------+
#|                  NETWORK                       |
#+------------------------------------------------+
vpc_name = "vpc-staging"
vpc_cidr = "10.0.0.0/16"

# Availability zones are assigned in main.tf:
#   central                -> central_availability_zone (any AZ except az[0])
#   compute, data, network -> az[0]
subnets = {
  central = {
    name       = "central-subnet-staging"
    cidr       = "10.0.0.0/24"
    gateway_ip = "10.0.0.1"
  }
  compute = {
    name       = "compute-subnet-staging"
    cidr       = "10.0.1.0/24"
    gateway_ip = "10.0.1.1"
  }
  data = {
    name       = "data-subnet-staging"
    cidr       = "10.0.2.0/24"
    gateway_ip = "10.0.2.1"
  }
  network = {
    name       = "network-subnet-staging"
    cidr       = "10.0.3.0/24"
    gateway_ip = "10.0.3.1"
  }
}

# Leave null to use the first AZ after az[0], or set an explicit AZ (must not be az[0]).
central_availability_zone = null

#+------------------------------------------------+
#|                 NAT GATEWAY                    |
#+------------------------------------------------+
# Gateway sits in the network subnet; listed subnets get outbound internet (SNAT).
# The NAT EIP uses edge_eip_type.
nat_gateway_name       = "nat-staging"
nat_gateway_spec       = "1" # 1 small, 2 medium, 3 large, 4 extra-large
nat_gateway_subnet_key = "network"
nat_snat_subnet_keys   = ["compute", "data", "network"]
nat_bandwidth_name     = "bandwidth-nat-staging"
nat_bandwidth_size     = 10

#+------------------------------------------------+
#|               SECURITY GROUPS                  |
#+------------------------------------------------+
# Data tier: RDS and Kafka share one group (ports open to the VPC CIDR only).
# Redis (DCS) does not use security groups.
# The name is unchanged from the old db group, so the existing group is kept.
data_security_group_name = "sg-db-staging"
data_security_group_ports = {
  mysql = { port_min = 3306, port_max = 3306 }
  kafka = { port_min = 9092, port_max = 9095 }
}

# ECS: its own group. SSH is open to the VPC only - add your office/VPN IP
# (e.g. "203.0.113.10/32") to reach it through its public IP. Avoid 0.0.0.0/0.
ecs_security_group_name = "sg-ecs-staging"
ecs_ingress_rules = [
  { protocol = "tcp", port_min = 22, port_max = 22, remote_ip_prefix = "10.0.0.0/16" },
]

#+------------------------------------------------+
#|                  EIP TYPES                     |
#+------------------------------------------------+
# Only the CCE API server EIP uses regional BGP; every other EIP uses the edge-zone line.
cluster_eip_type = "5_bgp"
edge_eip_type    = "5_bgp-af-south-1-los1a"

#+------------------------------------------------+
#|                  CLUSTER                       |
#+------------------------------------------------+
cce_cluster_name       = "cce-staging"
cce_cluster_flavor     = "cce.s1.small"
cluster_bandwidth_name = "bandwidth-cce-staging"
cluster_bandwidth_size = 300
cluster_tags = {
  Company = "Company"
  Env     = "Staging"
}

# The partition and node pool use az[0]; it must belong to this border group.
iec_partition_border_group = "af-south-1-los1"

#+------------------------------------------------+
#|                  NODE POOL                     |
#+------------------------------------------------+
node_pool_name = "nodepool-staging"
node_flavor    = "c7n.4xlarge.2"
node_os        = "Ubuntu 22.04"
node_min_count = 0
node_max_count = 10

#+------------------------------------------------+
#|              DATABASE (RDS)  -> az[0], data    |
#+------------------------------------------------+
rds_name        = "rds-xzuap"
rds_flavor      = "rds.mysql.iec.n1.large.2"
rds_volume_size = 40

# OPTIONAL: set a number (Mbit/s) only if the RDS instance needs a public IP; null = private only.
rds_eip_bandwidth_size = 5

#+------------------------------------------------+
#|              CACHE (REDIS)   -> az[0], data    |
#+------------------------------------------------+
redis_name     = "dcs-1xk3"
redis_flavor   = "redis.proxy.xu1.large.4"
redis_capacity = 4

#+------------------------------------------------+
#|              LOAD BALANCER   -> az[0], network |
#+------------------------------------------------+
elb_name           = "elb-staging"
elb_bandwidth_name = "bandwidth-elb-staging"
elb_bandwidth_size = 10

#+------------------------------------------------+
#|              ECS INSTANCE    -> az[0], compute |
#+------------------------------------------------+
ecs_name       = "ecs-staging"
ecs_flavor     = "c7n.large.2"
ecs_image_name = "Ubuntu 22.04 server 64bit"

# Set a number (Mbit/s) to give the ECS a public IP on the edge line; null = private only.
ecs_eip_bandwidth_size = 5

#+------------------------------------------------+
#|              OBJECT STORAGE (OBS) -> edge site |
#+------------------------------------------------+
obs_bucket_name   = "obs-staging-los1a"
obs_edge_location = "af-south-1-los1a"

#+------------------------------------------------+
#|              KAFKA (DMS)     -> az[0], data    |
#+------------------------------------------------+
kafka_name              = "kafka-staging"
kafka_flavor_id         = "c6.2u4g.single" # console shows "kafka.2u4g.single"; the API ID is c6.2u4g.single
kafka_broker_num        = 1
kafka_storage_spec_code = "dms.physical.storage.ultra.v2" # Ultra-high I/O
kafka_storage_space     = 100
kafka_engine_version    = "2.7"

#+------------------------------------------------+
#|        AUTO SCALING  -> local zone az[0]       |
#+------------------------------------------------+
# Dedicated load balancer for AS (separate from elb-staging), network subnet.
as_elb_name           = "elb-as-staging"
as_elb_bandwidth_name = "bandwidth-elb-as-staging"
as_elb_bandwidth_size = 10

# Listener -> backend pool (instances are registered by the AS group)
as_listener_protocol     = "HTTP"
as_listener_port         = 80
as_backend_port          = 80
as_health_check_protocol = "HTTP"
as_health_check_path     = "/"

# AS group, compute subnet. Login: set as_key_pair, or export TF_VAR_as_admin_password.
as_name              = "as-staging"
as_flavor            = "c7n.large.2"
as_image_name        = "Ubuntu 22.04 server 64bit"
as_key_pair          = null
as_system_disk_type  = "GPSSD"
as_system_disk_size  = 40
as_min_instances     = 1
as_max_instances     = 4
as_desired_instances = 1

# true = the group can be deleted even while instances are launching (PENDING).
# Deletes those instances too. Set back to false if you want that safety check.
as_force_delete = true

# Scale out when average CPU >= 70%, scale in when <= 30%. Set to null for a fixed size.
as_cpu_scaling = {
  scale_out_threshold = 70
  scale_in_threshold  = 30
}

# Instances accept traffic on the backend port from inside the VPC (the ELB
# reaches members from its subnet) and SSH from inside the VPC.
as_security_group_name = "sg-as-staging"
as_ingress_rules = [
  { protocol = "tcp", port_min = 80, port_max = 80, remote_ip_prefix = "10.0.0.0/16" },
  { protocol = "tcp", port_min = 22, port_max = 22, remote_ip_prefix = "10.0.0.0/16" },
]

#==================================================================
#  ADVANCED SETTINGS (previously module defaults)
#  NOTE: these values are known to work. Changing them might result
#  in an error (invalid for the edge zone/flavor) or force Terraform
#  to destroy and recreate the resource. Run `terraform plan` first.
#==================================================================

#+------------------------------------------------+
#|              CCE CLUSTER (ADVANCED)            |
#+------------------------------------------------+
cluster_bandwidth_share_type     = "PER"      # changing this might result in an error
cluster_bandwidth_charge_mode    = "traffic"  # changing this might result in an error
cce_container_network_type       = "eni"      # changing this might result in an error / recreates the resource
cce_enable_distribute_management = true       # changing this might result in an error / recreates the resource
cce_partition_category           = "HomeZone" # changing this might result in an error / recreates the resource

#+------------------------------------------------+
#|              NODE POOL (ADVANCED)              |
#+------------------------------------------------+
node_pool_type                = "vm"    # changing this might result in an error / recreates the resource
node_initial_count            = 0       # changing this might result in an error
node_scale_enable             = true    # changing this might result in an error
node_scale_down_cooldown_time = 100     # changing this might result in an error
node_pool_priority            = 1       # changing this might result in an error
node_root_volume_size         = 40      # changing this might result in an error / recreates the resource
node_root_volume_type         = "GPSSD" # changing this might result in an error / recreates the resource
node_data_volume_size         = 100     # changing this might result in an error / recreates the resource
node_data_volume_type         = "GPSSD" # changing this might result in an error / recreates the resource

#+------------------------------------------------+
#|              RDS (ADVANCED)                    |
#+------------------------------------------------+
rds_charging_mode = "postPaid" # changing this might result in an error
rds_db_type       = "MySQL"    # changing this might result in an error / recreates the resource
rds_db_version    = "8.0"      # changing this might result in an error / recreates the resource
rds_volume_type   = "IECSSD"   # changing this might result in an error / recreates the resource

#+------------------------------------------------+
#|              REDIS (ADVANCED)                  |
#+------------------------------------------------+
redis_engine         = "Redis"    # changing this might result in an error / recreates the resource
redis_engine_version = "6.0"      # changing this might result in an error / recreates the resource
redis_charging_mode  = "postPaid" # changing this might result in an error

#+------------------------------------------------+
#|              ELB (ADVANCED)                    |
#+------------------------------------------------+
elb_bandwidth_share_type  = "PER"     # changing this might result in an error
elb_bandwidth_charge_mode = "traffic" # changing this might result in an error
elb_autoscaling_enabled   = true      # changing this might result in an error
elb_l4_flavor_id          = null      # null = look up automatically; changing this might result in an error
elb_l7_flavor_id          = null      # null = look up automatically; changing this might result in an error

#+------------------------------------------------+
#|              ECS (ADVANCED)                    |
#+------------------------------------------------+
ecs_charging_mode               = "postPaid" # changing this might result in an error
ecs_system_disk_type            = "GPSSD"    # changing this might result in an error / recreates the resource
ecs_system_disk_size            = 40         # changing this might result in an error (cannot be shrunk)
ecs_data_disks                  = []         # changing this might result in an error / recreates the resource
ecs_delete_disks_on_termination = false      # changing this might result in an error

#+------------------------------------------------+
#|              OBS (ADVANCED)                    |
#+------------------------------------------------+
obs_storage_class = "STANDARD" # changing this might result in an error
obs_acl           = "private"  # changing this might result in an error
obs_versioning    = false      # changing this might result in an error (cannot be fully disabled once enabled)
obs_force_destroy = false      # changing this might result in an error
obs_encryption    = false      # changing this might result in an error
obs_sse_algorithm = "kms"      # changing this might result in an error
obs_kms_key_id    = null       # null = default key; changing this might result in an error

#+------------------------------------------------+
#|              KAFKA (ADVANCED)                  |
#+------------------------------------------------+
kafka_charging_mode = "postPaid" # changing this might result in an error / recreates the resource
kafka_ssl_enable    = false      # changing this might result in an error / recreates the resource
kafka_access_user   = null       # required if kafka_ssl_enable = true; changing this might result in an error
