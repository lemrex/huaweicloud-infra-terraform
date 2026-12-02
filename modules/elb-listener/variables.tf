#+------------------------------------------------+
#|                  LISTENER                      |
#+------------------------------------------------+
variable "loadbalancer_id" {
  description = "ID of the dedicated load balancer"
  type        = string
}

variable "listener_name" {
  description = "Name of the listener"
  type        = string
}

variable "listener_protocol" {
  description = "Listener (and pool) protocol"
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["TCP", "UDP", "HTTP"], var.listener_protocol)
    error_message = "listener_protocol must be TCP, UDP or HTTP (HTTPS needs a certificate, not supported by this module)."
  }
}

variable "listener_port" {
  description = "Port the listener accepts traffic on"
  type        = number
  default     = 80

  validation {
    condition     = var.listener_port >= 1 && var.listener_port <= 65535
    error_message = "listener_port must be between 1 and 65535."
  }
}

variable "idle_timeout" {
  description = "Idle timeout in seconds"
  type        = number
  default     = 60
}

variable "request_timeout" {
  description = "Request timeout in seconds (HTTP only)"
  type        = number
  default     = 60
}

variable "response_timeout" {
  description = "Response timeout in seconds (HTTP only)"
  type        = number
  default     = 60
}

#+------------------------------------------------+
#|                    POOL                        |
#+------------------------------------------------+
variable "pool_name" {
  description = "Name of the backend server group"
  type        = string
}

variable "lb_method" {
  description = "Load balancing algorithm"
  type        = string
  default     = "ROUND_ROBIN"

  validation {
    condition     = contains(["ROUND_ROBIN", "LEAST_CONNECTIONS", "SOURCE_IP"], var.lb_method)
    error_message = "lb_method must be ROUND_ROBIN, LEAST_CONNECTIONS or SOURCE_IP."
  }
}

variable "backend_port" {
  description = "Port the backend servers listen on (also used by the health check)"
  type        = number
  default     = 80

  validation {
    condition     = var.backend_port >= 1 && var.backend_port <= 65535
    error_message = "backend_port must be between 1 and 65535."
  }
}

#+------------------------------------------------+
#|                HEALTH CHECK                    |
#+------------------------------------------------+
variable "health_check_protocol" {
  description = "Health check protocol"
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["TCP", "HTTP", "UDP_CONNECT"], var.health_check_protocol)
    error_message = "health_check_protocol must be TCP, HTTP or UDP_CONNECT."
  }
}

variable "health_check_path" {
  description = "Health check URL path (HTTP only)"
  type        = string
  default     = "/"
}

variable "health_check_status_code" {
  description = "Healthy HTTP status codes, e.g. \"200\" or \"200-399\" (HTTP only)"
  type        = string
  default     = "200"
}

variable "health_check_interval" {
  description = "Seconds between health checks (1-50)"
  type        = number
  default     = 10

  validation {
    condition     = var.health_check_interval >= 1 && var.health_check_interval <= 50
    error_message = "health_check_interval must be between 1 and 50."
  }
}

variable "health_check_timeout" {
  description = "Health check timeout in seconds (1-50, less than the interval)"
  type        = number
  default     = 5

  validation {
    condition     = var.health_check_timeout >= 1 && var.health_check_timeout <= 50
    error_message = "health_check_timeout must be between 1 and 50."
  }
}

variable "health_check_max_retries" {
  description = "Consecutive successes before a member is marked healthy (1-10)"
  type        = number
  default     = 3

  validation {
    condition     = var.health_check_max_retries >= 1 && var.health_check_max_retries <= 10
    error_message = "health_check_max_retries must be between 1 and 10."
  }
}
