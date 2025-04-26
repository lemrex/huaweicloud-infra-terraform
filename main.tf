
#+------------------------------------------------+
#|                    VPC                         |
#+------------------------------------------------+
module "vpc" {
  source   = "./modules/vpc"
  vpc_name = "vpc-${var.tenant_name}"
  vpc_cidr = "10.0.0.0/16"
}


#+------------------------------------------------+
#|                    SUBNET                      |
#+------------------------------------------------+
module "subnet" {
  source = "./modules/subnet"
  vpc    = module.vpc.vpc_id
  subnet1_name       = "data-subnet-${var.tenant_name}"
  subnet1_cidr       = "10.0.1.0/24"
  subnet1_gateway_ip = "10.0.1.1"

  subnet2_name       = "compute-subnet_${var.tenant_name}"
  subnet2_cidr       = "10.0.2.0/24"
  subnet2_gateway_ip = "10.0.2.1"
}


#+------------------------------------------------+
#|                    CLUSTER                     |
#+------------------------------------------------+
module "cce" {
  source                = "./modules/cce"
  pool_name             = "nodepool-${var.tenant_name}"
  cluster_os            = "Ubuntu 22.04"
  vpc_id                = module.vpc.vpc_id
  subnet_id             = module.subnet.compute_subnet_id
  ipv4_subnet_id        = module.subnet.ipv4_subnet_id
  password              = var.node_password
  cce_cluster_name      = "cce-${var.tenant_name}"
  bandwidth_name        = "cluster_bandwidth_${var.tenant_name}"
  eip_type              = "5_bgp"
  bandwidth_share_type  = "PER"
  bandwidth_size        = 300
  bandwidth_charge_mode = "traffic"
  flavor_id             = "c7n.2xlarge.2"    
  initial_node_count = 1
  min_node_count = 1
  max_node_count = 3
  scale_down_cooldown_time = 0
  elb_id = module.elb.elb_id
}





#+------------------------------------------------+
#|            NETWORK SECURITY GROUP              |
#+------------------------------------------------+
module "nsg" {
  source              = "./modules/nsg"
  security_group_name = "sg-data-${var.tenant_name}"
}


# #+------------------------------------------------+
# #|                  RDS                           |
# #+------------------------------------------------+
# module "rds" {
#   source                = "./modules/rds"
#   rds_name              = "rds-${var.tenant_name}"
#   rds_flavor            = "rds.pg.n1.xlarge.2"   
#   db_version            = "16"
#   vpc_id                = module.vpc.vpc_id
#   subnet_id             = module.subnet.data_subnet_id
#   security_group_id     = module.nsg.data_security_group_id
#   availability_zone     = "af-south-1a"
#   db_password           = var.db_password
#   volume_size           = 40
#   backup_start_time     = "08:00-09:00"
#   backup_keep_days      = 5
#   eip_type              = "5_bgp"
#   bandwidth_share_type  = "PER"
#   bandwidth_name        = "rds_bandwidth"
#   bandwidth_size        = 300
#   bandwidth_charge_mode = "traffic"
# }
	



#+------------------------------------------------+
#|                  NAT                           |
#+------------------------------------------------+
module "nat" {
  source                = "./modules/nat"
  gateway_name          = "nat-${var.tenant_name}"
  gateway_specification = 1
  vpc_id                = module.vpc.vpc_id
  network_id            = module.subnet.compute_subnet_id
  eip_type              = "5_bgp"
  bandwidth_share_type  = "PER"
  bandwidth_name        = "nat_bandwidth_${var.tenant_name}"
  bandwidth_size        = 300
  bandwidth_charge_mode = "traffic"
}



#+------------------------------------------------+
#|                  ELB                           |
#+------------------------------------------------+
module "elb" {
  source            = "./modules/elb"
  elb_name          = "elb-${var.tenant_name}"
  vpc_id            = module.vpc.vpc_id
  ipv4_subnet_id    = module.subnet.data_ipv4_subnet_network_id
  availability_zone = ["af-south-1a", "af-south-1b"]
  eip_type              = "5_bgp"
  bandwidth_share_type  = "PER"
  bandwidth_charge_mode = "traffic"
  bandwidth_size        = 300
  bandwidth_name        = "elb-bandwith_${var.tenant_name}"
}



# #+------------------------------------------------+
# #|                  DDS (MongoDB)                 |
# #+------------------------------------------------+
# module "dds" {
#   source = "./modules/dds"  
  
#   dds_name           = "dds-${var.tenant_name}"
#   availability_zone  = "af-south-1a,af-south-1b,af-south-1c"
#   vpc_id             = module.vpc.vpc_id
#   subnet_network_id  = module.subnet.data_subnet_id
#   security_group_id  = module.nsg.data_security_group_id
#   dds_password       = var.db_password
#   mode               = "ReplicaSet"

#   datastore_type     = "DDS-Community"    
#   datastore_version  = "4.0"
#   dds_storage_engine = "wiredTiger"     

#   dds_flavor_type    = "replica"
#   dds_flavor_num     = 3   
#   dds_storage_type   = "ULTRAHIGH"  
#   dds_storage_size   = 100          
#   dds_spec_code      = "dds.mongodb.s6.large.2.repset" 
# }



#+------------------------------------------------+
#|                  Nginx-ingress                 |
#+------------------------------------------------+
module "add-ons" {
  source = "./modules/cce-addons"
  elb_id = module.elb.elb_id
  cluster_id = module.cce.cluster_id
}



#+------------------------------------------------+
#|                 Middleware                     |
#+------------------------------------------------+
module "middleware" {
  source = "./modules/middleware"
  kubeconfig = module.cce.kubeconfig
}



