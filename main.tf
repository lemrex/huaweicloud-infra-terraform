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

  vpc_id                = module.vpc.vpc_id
  subnet_id             = module.subnet.compute_subnet_id
  ipv4_subnet_id        = module.subnet.ipv4_subnet_id
  
  cce_cluster_name      = "cce-${var.tenant_name}"
  bandwidth_name        = "cluster_bandwidth_${var.tenant_name}"
  eip_type              = "5_bgp"
  bandwidth_share_type  = "PER"
  bandwidth_size        = 300
  bandwidth_charge_mode = "traffic"


}
