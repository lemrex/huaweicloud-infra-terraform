#+------------------------------------------------+
#|          LISTENER -> POOL -> HEALTH CHECK      |
#+------------------------------------------------+
resource "huaweicloud_elb_listener" "listener" {
  name            = var.listener_name
  loadbalancer_id = var.loadbalancer_id
  protocol        = var.listener_protocol
  protocol_port   = var.listener_port
  idle_timeout    = var.idle_timeout

  # HTTP/HTTPS only
  request_timeout  = contains(["HTTP", "HTTPS"], var.listener_protocol) ? var.request_timeout : null
  response_timeout = contains(["HTTP", "HTTPS"], var.listener_protocol) ? var.response_timeout : null
}

# Backend server group. Members are added by the AS group (or anything else)
# via the pool ID; the pool protocol must match the listener protocol.
resource "huaweicloud_elb_pool" "pool" {
  name        = var.pool_name
  listener_id = huaweicloud_elb_listener.listener.id
  protocol    = var.listener_protocol
  lb_method   = var.lb_method
}

resource "huaweicloud_elb_monitor" "monitor" {
  pool_id     = huaweicloud_elb_pool.pool.id
  protocol    = var.health_check_protocol
  port        = var.backend_port
  interval    = var.health_check_interval
  timeout     = var.health_check_timeout
  max_retries = var.health_check_max_retries

  # HTTP/HTTPS only
  url_path    = contains(["HTTP", "HTTPS"], var.health_check_protocol) ? var.health_check_path : null
  status_code = contains(["HTTP", "HTTPS"], var.health_check_protocol) ? var.health_check_status_code : null
}
