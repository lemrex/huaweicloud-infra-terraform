resource "huaweicloud_cce_addon" "metrics_server" {
  cluster_id    = var.cluster_id
  template_name = "metrics-server"
  version       = "1.3.68"

  values {
    basic_json = jsonencode({
      image_version     = "v0.6.2"
      swr_addr          = "swr.af-south-1.myhuaweicloud.com"
      swr_user          = "hwofficial"
      rbac_enabled      = true
      cluster_version   = "v1.30"
    })

    custom_json = jsonencode({
      annotations           = {}
      multiAZBalance        = false
      multiAZEnabled        = false
      node_match_expressions = []
      tolerations = [
        {
          effect             = "NoExecute"
          key                = "node.kubernetes.io/not-ready"
          operator           = "Exists"
          tolerationSeconds  = 60
        },
        {
          effect             = "NoExecute"
          key                = "node.kubernetes.io/unreachable"
          operator           = "Exists"
          tolerationSeconds  = 60
        }
      ]
    })

    flavor_json = jsonencode({
      description = "custom resources"
      name        = "custom-resources"
      resources = [
        {
          name         = "metrics-server"
          limitsCpu    = "100m"
          requestsCpu  = "100m"
          replicas     = 1
          limitsMem    = "500Mi"
          requestsMem  = "300Mi"
        }
      ]
      size     = "custom"
      category = ["CCE", "Turbo"]
    })
  }
}
