output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "subnet_ids" {
  description = "Subnet IDs, keyed by subnet key"
  value       = module.subnet.subnet_ids
}

output "cluster_id" {
  description = "ID of the CCE cluster"
  value       = module.cce.cluster_id
}

output "cluster_name" {
  description = "Name of the CCE cluster (used by the addons stage)"
  value       = module.cce.cluster_name
}

output "primary_availability_zone" {
  description = "az[0]: compute, data and network subnets, partition and node pool"
  value       = local.primary_az
}

output "central_availability_zone" {
  description = "AZ of the central subnet (CCE cluster control plane)"
  value       = local.central_az
}

output "rds_id" {
  description = "ID of the RDS instance"
  value       = module.rds.rds_id
}

output "rds_private_ips" {
  description = "Private IPs of the RDS instance"
  value       = module.rds.private_ips
}

output "redis_id" {
  description = "ID of the Redis instance"
  value       = module.redis.redis_id
}

output "redis_endpoint" {
  description = "Private IP and port of the Redis instance"
  value       = "${module.redis.private_ip}:${module.redis.port}"
}

output "elb_id" {
  description = "ID of the load balancer (needed by the nginx-ingress add-on)"
  value       = module.elb.elb_id
}

output "ecs_id" {
  description = "ID of the ECS instance"
  value       = module.ecs.ecs_id
}

output "ecs_private_ip" {
  description = "Private IP of the ECS instance"
  value       = module.ecs.private_ip
}

output "ecs_public_ip" {
  description = "Public IP of the ECS instance, or null"
  value       = module.ecs.public_ip
}

output "rds_public_ip" {
  description = "Public IP of the RDS instance, or null"
  value       = module.rds.public_ip
}

output "elb_l4_flavor_id" {
  description = "ELB network (L4) flavor"
  value       = module.elb.l4_flavor_id
}

output "elb_l7_flavor_id" {
  description = "ELB application (L7) flavor"
  value       = module.elb.l7_flavor_id
}

output "obs_bucket_domain_name" {
  description = "Domain name of the OBS bucket"
  value       = module.obs.bucket_domain_name
}

output "kafka_connect_address" {
  description = "Kafka broker connection address(es)"
  value       = module.kafka.connect_address
}

output "nat_eip_address" {
  description = "Public IP used by the NAT gateway for outbound traffic"
  value       = module.eip["nat"].address
}

output "security_group_ids" {
  description = "Security group IDs, keyed by name"
  value       = { for k, sg in module.security_group : sg.name => sg.id }
}

output "eip_addresses" {
  description = "All public IPs in the stack, keyed by owner (cce, elb, nat, rds, ecs)"
  value       = { for k, e in module.eip : k => e.address }
}

output "as_elb_public_ip" {
  description = "Public IP of the auto scaling load balancer"
  value       = module.eip["as_elb"].address
}

output "as_group_id" {
  description = "ID of the auto scaling group"
  value       = module.autoscaling.group_id
}

output "as_pool_id" {
  description = "ID of the AS load balancer backend pool"
  value       = module.as_listener.pool_id
}
