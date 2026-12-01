output "cluster_id" {
  description = "ID of the CCE cluster"
  value       = huaweicloud_cce_cluster.cluster.id
}

output "cluster_name" {
  description = "Name of the CCE cluster"
  value       = huaweicloud_cce_cluster.cluster.name
}

output "cluster_security_group_id" {
  description = "Security group ID of the CCE cluster"
  value       = huaweicloud_cce_cluster.cluster.security_group_id
}

output "kubeconfig" {
  description = "Raw kubeconfig of the CCE cluster"
  value       = huaweicloud_cce_cluster.cluster.kube_config_raw
  sensitive   = true
}
