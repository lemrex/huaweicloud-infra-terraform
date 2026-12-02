#+------------------------------------------------+
#|                    IMAGE                       |
#+------------------------------------------------+
data "huaweicloud_images_image" "image" {
  count       = var.image_id == null ? 1 : 0
  name        = var.image_name
  most_recent = true
}

locals {
  image_id = coalesce(var.image_id, try(data.huaweicloud_images_image.image[0].id, null))

  # Linux password login via cloud-init (admin_pass only works for Windows).
  user_data = var.user_data != null ? var.user_data : (
    var.admin_password == null ? null : base64encode(<<-EOT
      #cloud-config
      chpasswd:
        list: |
          root:${var.admin_password}
        expire: false
      ssh_pwauth: true
    EOT
    )
  )

  # Every instance_config change replaces the configuration, so the name carries
  # a hash of its inputs; with create_before_destroy the group swaps over cleanly.
  config_hash = substr(sha1(jsonencode({
    flavor   = var.flavor_id
    image    = local.image_id
    key      = var.key_pair
    sg       = var.security_group_ids
    disk     = [var.system_disk_type, var.system_disk_size]
    userdata = local.user_data
  })), 0, 8)
}

#+------------------------------------------------+
#|            SCALING CONFIGURATION               |
#+------------------------------------------------+
resource "huaweicloud_as_configuration" "config" {
  scaling_configuration_name = "${var.name}-${local.config_hash}"

  instance_config {
    flavor             = var.flavor_id
    image              = local.image_id
    key_name           = var.key_pair
    security_group_ids = var.security_group_ids
    user_data          = local.user_data
    charging_mode      = var.charging_mode

    disk {
      disk_type   = "SYS"
      volume_type = var.system_disk_type
      size        = var.system_disk_size
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

#+------------------------------------------------+
#|                SCALING GROUP                   |
#+------------------------------------------------+
resource "huaweicloud_as_group" "group" {
  scaling_group_name       = var.name
  scaling_configuration_id = huaweicloud_as_configuration.config.id

  min_instance_number    = var.min_instances
  max_instance_number    = var.max_instances
  desire_instance_number = var.desired_instances
  cool_down_time         = var.cool_down_time

  vpc_id             = var.vpc_id
  availability_zones = var.availability_zones

  networks {
    id = var.subnet_id
  }

  security_groups {
    id = var.security_group_ids[0]
  }

  # Register instances in the ELB backend pool(s)
  dynamic "lbaas_listeners" {
    for_each = var.lb_pools
    content {
      pool_id       = lbaas_listeners.value.pool_id
      protocol_port = lbaas_listeners.value.port
    }
  }

  health_periodic_audit_method       = length(var.lb_pools) > 0 ? "ELB_AUDIT" : "NOVA_AUDIT"
  health_periodic_audit_time         = var.health_audit_time
  health_periodic_audit_grace_period = length(var.lb_pools) > 0 ? var.health_audit_grace_period : null

  instance_terminate_policy = var.instance_terminate_policy
  delete_publicip           = true
  delete_instances          = "yes"
  force_delete              = var.force_delete

  tags = var.tags
}

#+------------------------------------------------+
#|        CPU-BASED SCALING POLICIES (optional)   |
#+------------------------------------------------+
locals {
  cpu_policies = var.cpu_scaling == null ? {} : {
    scale-out = {
      operator  = ">="
      threshold = var.cpu_scaling.scale_out_threshold
      operation = "ADD"
      count     = var.cpu_scaling.scale_out_by
    }
    scale-in = {
      operator  = "<="
      threshold = var.cpu_scaling.scale_in_threshold
      operation = "REMOVE"
      count     = var.cpu_scaling.scale_in_by
    }
  }
}

resource "huaweicloud_ces_alarmrule" "cpu" {
  for_each = local.cpu_policies

  alarm_name = "${var.name}-cpu-${each.key}"

  metric {
    namespace   = "SYS.AS"
    metric_name = "cpu_util"

    dimensions {
      name  = "AutoScalingGroup"
      value = huaweicloud_as_group.group.id
    }
  }

  condition {
    period              = var.cpu_scaling.period
    filter              = "average"
    comparison_operator = each.value.operator
    value               = each.value.threshold
    unit                = "%"
    count               = var.cpu_scaling.evaluation_periods
  }

  alarm_actions {
    type              = "autoscaling"
    notification_list = []
  }
}

resource "huaweicloud_as_policy" "cpu" {
  for_each = local.cpu_policies

  scaling_policy_name = "${var.name}-${each.key}"
  scaling_group_id    = huaweicloud_as_group.group.id
  scaling_policy_type = "ALARM"
  alarm_id            = huaweicloud_ces_alarmrule.cpu[each.key].id
  cool_down_time      = var.cool_down_time

  scaling_policy_action {
    operation       = each.value.operation
    instance_number = each.value.count
  }
}
