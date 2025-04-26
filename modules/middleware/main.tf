resource "helm_release" "redis" {
  name  = "redis"
  chart = "redis"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  version    = "20.13.1" 

  set {
    name  = "replica.replicaCount"
    value = "2"
  }

  set {
    name  = "persistence.enabled"
    value = "true"
  }

  set {
    name  = "global.storageClass"
    value = "csi-disk-retain"
  }

  set {
    name  = "persistence.size"
    value = "8Gi"
  }

  set {
    name  = "master.persistence.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }
  set {
    name  = "sentinel.persistence.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }

  set {
    name  = "replica.persistence.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }    
}


resource "helm_release" "kafka" {
  name  = "kafka"
  chart = "kafka"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  version = "32.2.0"

  set {
    name  = "replicaCount"
    value = "3"
  }

  set {
    name  = "persistence.enabled"
    value = "true"
  }

  set {
    name  = "global.defaultStorageClass"
    value = "csi-disk-retain"
  }

  set {
    name  = "persistence.size"
    value = "8Gi"
  }

  set {
    name  = "zookeeper.persistence.enabled"
    value = "true"
  }

  set {
    name  = "zookeeper.persistence.storageClass"
    value = "csi-disk-retain"
  }

  set {
    name  = "zookeeper.persistence.size"
    value = "8Gi"
  }

  set {
    name  = "broker.persistence.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }

  set {
    name  = "broker.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }

  set {
    name  = "controller.persistence.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  } 

  set {
    name  = "controller.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }  


set {
  name  = "broker.persistentVolumeClaimRetentionPolicy.whenDeleted"
  value = "Retain"
}

set {
  name  = "broker.persistentVolumeClaimRetentionPolicy.whenScaled"
  value = "Retain"
}

}



resource "helm_release" "rabbitmq" {
  name  = "rabbitmq"
  chart = "rabbitmq"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  version = "16.0.0"

  set {
    name  = "replicaCount"
    value = "2"
  }

  set {
    name  = "persistence.enabled"
    value = "true"
  }

  set {
    name  = "global.storageClass"
    value = "csi-disk-retain"
  }

  set {
    name  = "persistence.size"
    value = "18Gi"
  }

  set {
  name  = "persistentVolumeClaimRetentionPolicy.enabled"
  value = "true"
  }

  set {
    name  = "persistence.persistentVolumeClaimRetentionPolicy.enabled"
    value = "true"
  }  
}


