variable "elb_id" {}
variable "cluster_id" {}

resource "huaweicloud_cce_addon" "nginx_ingress" {
  cluster_id    = var.cluster_id
  template_name = "nginx-ingress"
  version       = "3.0.34"

  values {
    basic_json = jsonencode({
      swr_addr         = "swr.af-south-1.myhuaweicloud.com"
      swr_user         = "hwofficial"
      tag              = "v1.11.2"
      rbac_enabled     = true
      cluster_version  = "v1.28"
    })

    custom_json = jsonencode({
      admissionWebhooks = {
        enabled = true
      }
      config = {
        allow-backend-server-header    = "false"
        enable-underscores-in-headers = "false"
        generate-request-id            = "true"
        ignore-invalid-headers         = "true"
        keep-alive-requests            = "100"
        max-worker-connections         = "65536"
        proxy-body-size                = "20m"
        proxy-connect-timeout          = "10"
        reuse-port                     = "true"
        server-tokens                  = "false"
        ssl-redirect                   = "false"
        upstream-keepalive-connections = "320"
        upstream-keepalive-timeout      = "900"
        worker-cpu-affinity             = "auto"
      }
      defaultBackend = {
        enabled = true
      }
      defaultBackendService = ""
      extraArgs = {
        default-ssl-certificate = ""
      }
      extraInitContainers = [
        {
          command = [
            "sh",
            "-c",
            "if [ \"$POD_IP\" != \"$HOST_IP\" ]; then\n  mount -o remount rw /proc/sys\n  if [ $? -eq 0 ]; then\n    sysctl -w net.core.somaxconn=65535\n    sysctl -w net.ipv4.ip_local_port_range=\"1024 65535\"\n    sysctl -w net.ipv4.tcp_fin_timeout=15\n    sysctl -w net.netfilter.nf_conntrack_tcp_timeout_time_wait=30\n  else\n    echo \"Failed to remount /proc/sys as read-write. Skipping sysctl commands.\"\n  fi\nfi\n"
          ]
          env = [
            {
              name = "POD_IP"
              valueFrom = {
                fieldRef = {
                  apiVersion = "v1"
                  fieldPath  = "status.podIP"
                }
              }
            },
            {
              name = "HOST_IP"
              valueFrom = {
                fieldRef = {
                  apiVersion = "v1"
                  fieldPath  = "status.hostIP"
                }
              }
            }
          ]
          image = "swr.af-south-1.myhuaweicloud.com/hwofficial/nginx-ingress:v1.11.2"
          name  = "setsysctl"
          securityContext = {
            capabilities = {
              add  = ["SYS_ADMIN"]
              drop = ["ALL"]
            }
            runAsGroup = 0
            runAsUser  = 0
          }
        }
      ]
      headers          = {}
      ingressClass     = "nginx"
      ipFamilies       = []
      ipFamilyPolicy   = {}
      maxmindLicenseKey = ""
      metrics = {
        enabled                = true
        excludeSocketMetrics  = "nginx_ingress_controller_success,nginx_ingress_controller_header_duration_seconds,nginx_ingress_controller_ingress_upstream_latency_seconds"
        paramEnabled          = true
      }
      multiAZBalance    = false
      multiAZEnabled    = false
      namespace         = "kube-system"
      nodeSelector      = {}
      node_match_expressions = []
      podLabels         = {}
      service = {
        annotations = {
          "kubernetes.io/elb.class" = "performance"
          "kubernetes.io/elb.id"    =  var.elb_id
        }
        loadBalancerIP = ""
      }
      tcp        = {}
      tolerations = [
        {
          effect = "NoExecute"
          key    = "node.kubernetes.io/not-ready"
          operator = "Exists"
          tolerationSeconds = 60
        },
        {
          effect = "NoExecute"
          key    = "node.kubernetes.io/unreachable"
          operator = "Exists"
          tolerationSeconds = 60
        }
      ]
      udp = {}
    })

    flavor_json = jsonencode({
      description = "custom resources"
      name        = "custom-resources"
      resources = [
        {
          name        = "cceaddon-nginx-ingress-controller"
          limitsCpu   = "200m"
          requestsCpu = "200m"
          replicas    = 1
          limitsMem   = "250Mi"
          requestsMem = "250Mi"
        },
        {
          name        = "cceaddon-nginx-ingress-default-backend"
          limitsCpu   = "200m"
          requestsCpu = "200m"
          replicas    = 1
          limitsMem   = "250Mi"
          requestsMem = "250Mi"
        }
      ]
      size     = "custom"
      category = ["CCE", "Turbo"]
    })
  }
}
