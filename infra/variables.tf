#+------------------------------------------------+
#|                  PROVIDER                      |
#+------------------------------------------------+
variable "region" {
  description = "Huawei Cloud region"
  type        = string
}

variable "access_key" {
  description = "Huawei Cloud access key (pass via TF_VAR_access_key)"
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Huawei Cloud secret key (pass via TF_VAR_secret_key)"
  type        = string
  sensitive   = true
}

#+------------------------------------------------+
#|                  NETWORK                       |
#+------------------------------------------------+
variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "subnets" {
  description = <<-EOT
    Subnets to create, keyed by logical name. Must contain exactly: central, compute, data, network.
    Availability zones are assigned automatically:
      - central                 -> var.central_availability_zone (any AZ except az[0])
      - compute, data, network  -> az[0]
  EOT
  type = map(object({
    name       = string
    cidr       = string
    gateway_ip = optional(string)
  }))

  validation {
    condition     = toset(keys(var.subnets)) == toset(["central", "compute", "data", "network"])
    error_message = "subnets must contain exactly these keys: central, compute, data, network."
  }
}

variable "central_availability_zone" {
  description = "AZ for the central subnet (CCE cluster control plane). Any AZ except az[0]; null picks the first AZ after az[0]."
  type        = string
  default     = null

  validation {
    condition = var.central_availability_zone == null ? true : (
      contains(data.huaweicloud_availability_zones.available.names, var.central_availability_zone) &&
      var.central_availability_zone != data.huaweicloud_availability_zones.available.names[0]
    )
    error_message = "central_availability_zone must be an available AZ in the region and must not be az[0]."
  }
}

#+------------------------------------------------+
#|                  EIP TYPES                     |
#+------------------------------------------------+
variable "cluster_eip_type" {
  description = "EIP type for the CCE API server (regional BGP)"
  type        = string
}

variable "edge_eip_type" {
  description = "EIP type for every other EIP (edge zone BGP line, e.g. 5_bgp-af-south-1-los1a)"
  type        = string
}

#+------------------------------------------------+
#|                  CLUSTER                       |
#+------------------------------------------------+
variable "cce_cluster_name" {
  description = "Name of the CCE cluster"
  type        = string
}

variable "cce_cluster_flavor" {
  description = "CCE cluster flavor"
  type        = string
}

variable "cluster_bandwidth_name" {
  description = "Name of the cluster API server EIP bandwidth"
  type        = string
}

variable "cluster_bandwidth_size" {
  description = "Cluster API server EIP bandwidth size in Mbit/s"
  type        = number
}

variable "cluster_tags" {
  description = "Tags applied to the cluster EIP"
  type        = map(string)
}

variable "iec_partition_border_group" {
  description = "Public border group of the IEC partition"
  type        = string
}

#+------------------------------------------------+
#|                  NODE POOL                     |
#+------------------------------------------------+
variable "node_pool_name" {
  description = "Name of the node pool"
  type        = string
}

variable "node_flavor" {
  description = "Flavor of the worker nodes"
  type        = string
}

variable "node_os" {
  description = "Operating system of the worker nodes"
  type        = string
}

variable "node_min_count" {
  description = "Minimum number of worker nodes"
  type        = number
}

variable "node_max_count" {
  description = "Maximum number of worker nodes"
  type        = number
}

variable "node_password" {
  description = "Worker node login password (pass via TF_VAR_node_password)"
  type        = string
  sensitive   = true
}

#+------------------------------------------------+
#|                  DATABASE (RDS)                |
#+------------------------------------------------+
variable "rds_name" {
  description = "Name of the RDS instance"
  type        = string
}

variable "rds_flavor" {
  description = "RDS instance flavor"
  type        = string
}

variable "rds_volume_size" {
  description = "RDS storage size in GB"
  type        = number
}

variable "rds_eip_bandwidth_size" {
  description = "OPTIONAL. Public IP bandwidth (Mbit/s) for the RDS instance. Null = no public IP."
  type        = number
  default     = null
}

variable "db_password" {
  description = "Database root password (pass via TF_VAR_db_password)"
  type        = string
  sensitive   = true
}


#+------------------------------------------------+
#|                  CACHE (REDIS)                 |
#+------------------------------------------------+
variable "redis_name" {
  description = "Name of the DCS Redis instance"
  type        = string
}

variable "redis_flavor" {
  description = "DCS Redis flavor"
  type        = string
}

variable "redis_capacity" {
  description = "Redis capacity in GB (must match the flavor)"
  type        = number
}

variable "redis_password" {
  description = "Redis password (pass via TF_VAR_redis_password). Null means password-free access."
  type        = string
  sensitive   = true
  default     = null
}

#+------------------------------------------------+
#|                  LOAD BALANCER                 |
#+------------------------------------------------+
variable "elb_name" {
  description = "Name of the dedicated load balancer"
  type        = string
}

variable "elb_bandwidth_name" {
  description = "Name of the load balancer EIP bandwidth"
  type        = string
}

variable "elb_bandwidth_size" {
  description = "Load balancer EIP bandwidth size in Mbit/s"
  type        = number
}

#+------------------------------------------------+
#|                  ECS INSTANCE                  |
#+------------------------------------------------+
variable "ecs_name" {
  description = "Name of the ECS instance"
  type        = string
}

variable "ecs_flavor" {
  description = "ECS flavor (must be available in the local zone)"
  type        = string
}

variable "ecs_image_name" {
  description = "Image name for the ECS instance"
  type        = string
}

variable "ecs_admin_password" {
  description = "ECS admin password (pass via TF_VAR_ecs_admin_password)"
  type        = string
  sensitive   = true
}

variable "ecs_eip_bandwidth_size" {
  description = "Public IP bandwidth in Mbit/s for the ECS instance. Null = no public IP."
  type        = number
  default     = null
}

#+------------------------------------------------+
#|              OBJECT STORAGE (OBS)              |
#+------------------------------------------------+
variable "obs_bucket_name" {
  description = "Globally unique OBS bucket name"
  type        = string
}

variable "obs_edge_location" {
  description = "AZ ID of the edge (IEC) site for the bucket, e.g. af-south-1-los1a"
  type        = string
}

#+------------------------------------------------+
#|                  KAFKA (DMS)                   |
#+------------------------------------------------+
variable "kafka_name" {
  description = "Name of the Kafka instance"
  type        = string
}

variable "kafka_flavor_id" {
  description = "Kafka flavor"
  type        = string
}

variable "kafka_broker_num" {
  description = "Number of Kafka brokers"
  type        = number
}

variable "kafka_storage_spec_code" {
  description = "Kafka disk type (dms.physical.storage.ultra.v2 = Ultra-high I/O)"
  type        = string
}

variable "kafka_storage_space" {
  description = "Kafka storage space in GB"
  type        = number
}

variable "kafka_engine_version" {
  description = "Kafka engine version"
  type        = string
}

#+------------------------------------------------+
#| CCE CLUSTER (ADVANCED)                         |
#+------------------------------------------------+
variable "cluster_bandwidth_share_type" {
  description = "Cluster API server EIP bandwidth share type (PER or WHOLE)"
  type        = string
}

variable "cluster_bandwidth_charge_mode" {
  description = "Cluster API server EIP charge mode (traffic or bandwidth)"
  type        = string
}

variable "cce_container_network_type" {
  description = "Container network type (overlay_l2, vpc-router or eni)"
  type        = string
}

variable "cce_enable_distribute_management" {
  description = "Enable distributed (IEC partition) management"
  type        = bool
}

variable "cce_partition_category" {
  description = "Partition category (Default, HomeZone or IES)"
  type        = string
}

#+------------------------------------------------+
#| NODE POOL (ADVANCED)                           |
#+------------------------------------------------+
variable "node_pool_type" {
  description = "Node pool type (vm, ElasticBMS or pm)"
  type        = string
}

variable "node_initial_count" {
  description = "Initial number of nodes"
  type        = number
}

variable "node_scale_enable" {
  description = "Enable node pool autoscaling"
  type        = bool
}

variable "node_scale_down_cooldown_time" {
  description = "Cooldown (minutes) before scaling down"
  type        = number
}

variable "node_pool_priority" {
  description = "Node pool autoscaling priority"
  type        = number
}

variable "node_root_volume_size" {
  description = "Node root volume size in GB"
  type        = number
}

variable "node_root_volume_type" {
  description = "Node root volume type"
  type        = string
}

variable "node_data_volume_size" {
  description = "Node data volume size in GB"
  type        = number
}

variable "node_data_volume_type" {
  description = "Node data volume type"
  type        = string
}

#+------------------------------------------------+
#| RDS (ADVANCED)                                 |
#+------------------------------------------------+
variable "rds_charging_mode" {
  description = "RDS billing mode (postPaid or prePaid)"
  type        = string
}

variable "rds_db_type" {
  description = "Database engine (MySQL, PostgreSQL, SQLServer or MariaDB)"
  type        = string
}

variable "rds_db_version" {
  description = "Database engine version"
  type        = string
}

variable "rds_volume_type" {
  description = "RDS storage type"
  type        = string
}

#+------------------------------------------------+
#| REDIS (ADVANCED)                               |
#+------------------------------------------------+
variable "redis_engine" {
  description = "Cache engine (Redis or Memcached)"
  type        = string
}

variable "redis_engine_version" {
  description = "Redis version"
  type        = string
}

variable "redis_charging_mode" {
  description = "Redis billing mode (postPaid or prePaid)"
  type        = string
}

#+------------------------------------------------+
#| ELB (ADVANCED)                                 |
#+------------------------------------------------+
variable "elb_bandwidth_share_type" {
  description = "ELB EIP bandwidth share type (PER or WHOLE)"
  type        = string
}

variable "elb_bandwidth_charge_mode" {
  description = "ELB EIP charge mode (traffic or bandwidth)"
  type        = string
}

variable "elb_autoscaling_enabled" {
  description = "Let Huawei Cloud scale the ELB's elastic flavors"
  type        = bool
}

variable "elb_l4_flavor_id" {
  description = "ELB network (L4) flavor ID. Null = look up automatically."
  type        = string
}

variable "elb_l7_flavor_id" {
  description = "ELB application (L7) flavor ID. Null = look up automatically."
  type        = string
}

#+------------------------------------------------+
#| ECS (ADVANCED)                                 |
#+------------------------------------------------+
variable "ecs_charging_mode" {
  description = "ECS billing mode (postPaid, prePaid or spot)"
  type        = string
}

variable "ecs_system_disk_type" {
  description = "ECS system disk type"
  type        = string
}

variable "ecs_system_disk_size" {
  description = "ECS system disk size in GB"
  type        = number
}

variable "ecs_data_disks" {
  description = "ECS data disks"
  type = list(object({
    type = string
    size = number
  }))
}

variable "ecs_delete_disks_on_termination" {
  description = "Delete ECS data disks when the instance is destroyed"
  type        = bool
}

#+------------------------------------------------+
#| OBS (ADVANCED)                                 |
#+------------------------------------------------+
variable "obs_storage_class" {
  description = "Bucket storage class (STANDARD, WARM or COLD)"
  type        = string
}

variable "obs_acl" {
  description = "Bucket ACL"
  type        = string
}

variable "obs_versioning" {
  description = "Enable object versioning"
  type        = bool
}

variable "obs_force_destroy" {
  description = "Delete all objects when the bucket is destroyed"
  type        = bool
}

variable "obs_encryption" {
  description = "Enable default server-side encryption"
  type        = bool
}

variable "obs_sse_algorithm" {
  description = "Encryption algorithm (kms or AES256)"
  type        = string
}

variable "obs_kms_key_id" {
  description = "KMS key ID. Null = default key."
  type        = string
}

#+------------------------------------------------+
#| KAFKA (ADVANCED)                               |
#+------------------------------------------------+
variable "kafka_charging_mode" {
  description = "Kafka billing mode (postPaid or prePaid)"
  type        = string
}

variable "kafka_ssl_enable" {
  description = "Enable SASL/SSL access"
  type        = bool
}

variable "kafka_access_user" {
  description = "SASL username (used only when kafka_ssl_enable = true)"
  type        = string
}

variable "kafka_access_password" {
  description = "SASL password (pass via TF_VAR_kafka_access_password)"
  type        = string
  default     = null
  sensitive   = true
}

#+------------------------------------------------+
#|                 NAT GATEWAY                    |
#+------------------------------------------------+
variable "nat_gateway_name" {
  description = "Name of the NAT gateway"
  type        = string
}

variable "nat_gateway_spec" {
  description = "NAT gateway size: 1 small, 2 medium, 3 large, 4 extra-large"
  type        = string
}

variable "nat_gateway_subnet_key" {
  description = "Subnet the NAT gateway is attached to"
  type        = string
}

variable "nat_snat_subnet_keys" {
  description = "Subnets that get outbound internet through the NAT gateway (one SNAT rule each)"
  type        = list(string)
}

variable "nat_bandwidth_name" {
  description = "Name of the NAT gateway EIP bandwidth"
  type        = string
}

variable "nat_bandwidth_size" {
  description = "NAT gateway EIP bandwidth in Mbit/s"
  type        = number
}

#+------------------------------------------------+
#|               SECURITY GROUPS                  |
#+------------------------------------------------+
variable "data_security_group_name" {
  description = "Security group shared by RDS and Kafka"
  type        = string
}

variable "data_security_group_ports" {
  description = "TCP ports opened to the VPC CIDR in the data security group, keyed by service"
  type = map(object({
    port_min = number
    port_max = number
  }))
}

variable "ecs_security_group_name" {
  description = "Security group for the ECS instance"
  type        = string
}

variable "ecs_ingress_rules" {
  description = "Inbound rules for the ECS security group"
  type = list(object({
    protocol         = string
    port_min         = number
    port_max         = number
    remote_ip_prefix = string
  }))
}

#+------------------------------------------------+
#|                 AUTO SCALING                   |
#+------------------------------------------------+
variable "as_elb_name" {
  description = "Name of the dedicated load balancer for auto scaling"
  type        = string
}

variable "as_elb_bandwidth_name" {
  description = "Name of the AS load balancer EIP bandwidth"
  type        = string
}

variable "as_elb_bandwidth_size" {
  description = "AS load balancer EIP bandwidth in Mbit/s"
  type        = number
}

variable "as_listener_protocol" {
  description = "AS listener protocol (TCP, UDP or HTTP)"
  type        = string
}

variable "as_listener_port" {
  description = "Port the AS listener accepts traffic on"
  type        = number
}

variable "as_backend_port" {
  description = "Port the scaled instances serve on"
  type        = number
}

variable "as_health_check_protocol" {
  description = "Backend health check protocol (TCP or HTTP)"
  type        = string
}

variable "as_health_check_path" {
  description = "Health check URL path (HTTP only)"
  type        = string
}

variable "as_name" {
  description = "Name of the AS group"
  type        = string
}

variable "as_flavor" {
  description = "ECS flavor for scaled instances"
  type        = string
}

variable "as_image_name" {
  description = "Image name for scaled instances"
  type        = string
}

variable "as_key_pair" {
  description = "Existing SSH key pair for scaled instances. Null = use as_admin_password."
  type        = string
}

variable "as_admin_password" {
  description = "Root password for scaled instances (pass via TF_VAR_as_admin_password)"
  type        = string
  sensitive   = true
  default     = null
}

variable "as_system_disk_type" {
  description = "System disk type for scaled instances"
  type        = string
}

variable "as_system_disk_size" {
  description = "System disk size in GB for scaled instances"
  type        = number
}

variable "as_min_instances" {
  description = "Minimum number of instances"
  type        = number
}

variable "as_max_instances" {
  description = "Maximum number of instances"
  type        = number
}

variable "as_desired_instances" {
  description = "Desired number of instances"
  type        = number
}

variable "as_cpu_scaling" {
  description = "CPU-based scale out/in. Null = fixed size."
  type = object({
    scale_out_threshold = number
    scale_in_threshold  = number
    scale_out_by        = optional(number, 1)
    scale_in_by         = optional(number, 1)
    period              = optional(number, 300)
    evaluation_periods  = optional(number, 1)
  })
}

variable "as_security_group_name" {
  description = "Security group for the scaled instances"
  type        = string
}

variable "as_ingress_rules" {
  description = "Inbound rules for the AS security group"
  type = list(object({
    protocol         = string
    port_min         = number
    port_max         = number
    remote_ip_prefix = string
  }))
}

variable "as_force_delete" {
  description = "Delete the AS group even if instances are still launching (PENDING) or it is scaling"
  type        = bool
}
