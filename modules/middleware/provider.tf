provider "kubernetes" {
  host                   = jsondecode(var.kubeconfig)["clusters"][1]["cluster"]["server"]
  client_certificate     = base64decode(jsondecode(var.kubeconfig)["users"][0]["user"]["client-certificate-data"])
  client_key             = base64decode(jsondecode(var.kubeconfig)["users"][0]["user"]["client-key-data"])
  cluster_ca_certificate = base64decode(jsondecode(var.kubeconfig)["clusters"][0]["cluster"]["certificate-authority-data"])
}

provider "helm" {
  kubernetes {
    host                   = jsondecode(var.kubeconfig)["clusters"][1]["cluster"]["server"]
    client_certificate     = base64decode(jsondecode(var.kubeconfig)["users"][0]["user"]["client-certificate-data"])
    client_key             = base64decode(jsondecode(var.kubeconfig)["users"][0]["user"]["client-key-data"])
    cluster_ca_certificate = base64decode(jsondecode(var.kubeconfig)["clusters"][0]["cluster"]["certificate-authority-data"])
  }
}
