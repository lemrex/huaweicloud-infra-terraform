output "kubeconfig" {
  value = yamldecode(module.cce.kubeconfig)
}
