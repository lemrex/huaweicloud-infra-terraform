output "kubeconfig" {
  value = jsonencode(yamldecode(module.cce.kubeconfig))
}
