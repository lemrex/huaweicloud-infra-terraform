resource "huaweicloud_cce_addon" "autoscaler" {
  cluster_id           = "7a753158-21a6-11f0-81ea-0255ac1000d2"
  template_name  = "autoscaler"
  version              = "1.30.19"

  values {
    basic_json = jsonencode({
      cceEndpoint   = "https://cce.af-south-1.myhuaweicloud.com"
      ecsEndpoint   = "https://ecs.af-south-1.myhuaweicloud.com"
      image_version = "1.30.19"
      region        = "af-south-1"
      swr_addr      = "swr.af-south-1.myhuaweicloud.com"
      swr_user      = "hwofficial"
      rbac_enabled  = true
      cluster_version = "v1.30"
    })

    flavor_json = jsonencode({
      description = "High avaiable for 50 nodes in cluster"
      is_default  = false
      name        = "HA50"
      recommend_cluster_flavor_types = ["small"]
      size        = "small"
      category    = ["CCE", "Turbo"]
      resources = [
        {
          name         = "autoscaler"
          limitsCpu    = "500m"
          requestsCpu  = "100m"
          replicas     = 1
          limitsMem    = "500Mi"
          requestsMem  = "100Mi"
        }
      ]
    })

    custom_json =jsonencode({ 
      annotations                            = {}
      cluster_id                             = "7a753158-21a6-11f0-81ea-0255ac1000d2"
      coresTotal                             = 32000
      expander                               = "priority,least-waste,topology-balance"
      ignoreDaemonSetsUtilization            = false
      ignoreLocalVolumeNodeAffinity          = false
      initialNodeGroupBackoffDuration        = "5m"
      logLevel                               = 4
      maxEmptyBulkDeleteFlag                 = 10
      maxNodeGroupBackoffDuration            = "30m"
      maxNodeGroupBinPackingDuration         = "10s"
      maxNodeProvisionTime                   = 15
      maxNodesTotal                          = 1000
      memoryTotal                            = 128000
      multiAZBalance                         = false
      multiAZEnabled                         = false
      newEphemeralVolumesPodScaleUpDelay     = 10
      node_match_expressions                 = []
      resetUnNeededWhenScaleUp               = false
      scaleDownDelayAfterAdd                 = 10
      scaleDownDelayAfterDelete              = 10
      scaleDownDelayAfterFailure             = 3
      scaleDownEnabled                       = false
      scaleDownUnneededTime                  = 10
      scaleDownUtilizationThreshold          = 0.5
      scaleUpCpuUtilizationThreshold         = 1
      scaleUpMemUtilizationThreshold         = 1
      scaleUpUnscheduledPodEnabled           = true
      scaleUpUtilizationEnabled              = true
      scanInterval                           = "10s"
      skipNodesWithCustomControllerPods      = true
      tenant_id                              = "eecc7ec81ad346adbcde0a07fa343cb0"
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
      unremovableNodeRecheckTimeout = 5
    
  })
}
}