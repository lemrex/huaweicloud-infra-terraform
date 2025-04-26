output "cluster_security_group_id" {
  value = huaweicloud_cce_cluster.cluster.security_group_id
}

output "kubeconfig" {
  value = huaweicloud_cce_cluster.cluster.kube_config_raw
  sensitive = true
}

output "cluster_id" {
  value = huaweicloud_cce_cluster.cluster.id
}