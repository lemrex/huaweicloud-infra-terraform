output "elb_id" {
  description = "ID of the load balancer"
  value       = huaweicloud_elb_loadbalancer.basic.id
}

output "l4_flavor_id" {
  description = "L4 (network) flavor ID in use"
  value       = huaweicloud_elb_loadbalancer.basic.l4_flavor_id
}

output "l7_flavor_id" {
  description = "L7 (application) flavor ID in use"
  value       = huaweicloud_elb_loadbalancer.basic.l7_flavor_id
}
