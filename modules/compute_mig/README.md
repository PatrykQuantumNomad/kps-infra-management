# GCE Managed Instance Group module

This module allows creating a managed instance group supporting one or more application versions via instance templates. Optionally, a health check and an autoscaler can be created, and the managed instance group can be configured to be stateful.

Stateful disks can be created directly, as shown in the last example below.

## Examples

### Simple Example

This example shows how to manage a simple MIG that leverages the `compute-vm` module to manage the underlying instance template. The following sub-examples will only show how to enable specific features of this module, and won't replicate the combined setup.

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source     = "../modules/compute-vm"
  project_id = var.project_id
  name       = "nginx-template"
  zone       = "europe-west1-b"
  tags       = ["http-server", "ssh"]
  network_interfaces = [{
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
    nat        = false
    addresses  = null
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "../modules/compute_mig"
  project_id        = "my-project"
  location          = "europe-west1-b"
  name              = "mig-test"
  target_size       = 2
  instance_template = module.nginx-template.template.self_link
}
```

### Multiple Versions

If multiple versions are desired, use more `compute-vm` instances for the additional templates used in each version (not shown here), and reference them like this:

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source     = "../modules/compute-vm"
  project_id = var.project_id
  name       = "nginx-template"
  zone       = "europe-west1-b"
  tags       = ["http-server", "ssh"]
  network_interfaces = [{
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
    nat        = false
    addresses  = null
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "../modules/compute_mig"
  project_id        = "my-project"
  location          = "europe-west1-b"
  name              = "mig-test"
  target_size       = 3
  instance_template = module.nginx-template.template.self_link
  versions = {
    canary = {
      instance_template = module.nginx-template.template.self_link
      target_size = {
        fixed = 1
      }
    }
  }
}
```

### Health Check and Autohealing Policies

Autohealing policies can use an externally defined health check, or have this module auto-create one:

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source     = "./fabric/modules/compute-vm"
  project_id = var.project_id
  name       = "nginx-template"
  zone       = "europe-west1-b"
  tags       = ["http-server", "ssh"]
  network_interfaces = [{
    network    = var.vpc.self_link,
    subnetwork = var.subnet.self_link,
    nat        = false,
    addresses  = null
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "./fabric/modules/compute_mig"
  project_id        = "my-project"
  location          = "europe-west1-b"
  name              = "mig-test"
  target_size       = 3
  instance_template = module.nginx-template.template.self_link
  auto_healing_policies = {
    initial_delay_sec = 30
  }
  health_check_config = {
    enable_logging = true
    http = {
      port = 80
    }
  }
}
```

### Autoscaling

The module can create and manage an autoscaler associated with the MIG. When using autoscaling do not set the `target_size` variable or set it to `null`. Here we show a CPU utilization autoscaler, the other available modes are load balancing utilization and custom metric, like the underlying autoscaler resource.

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source     = "../modules/compute-vm"
  project_id = var.project_id
  name       = "nginx-template"
  zone       = "europe-west1-b"
  tags       = ["http-server", "ssh"]
  network_interfaces = [{
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
    nat        = false
    addresses  = null
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "../modules/compute_mig"
  project_id        = "my-project"
  location          = "europe-west1-b"
  name              = "mig-test"
  target_size       = 3
  instance_template = module.nginx-template.template.self_link
  autoscaler_config = {
    max_replicas    = 3
    min_replicas    = 1
    cooldown_period = 30
    scaling_signals = {
      cpu_utilization = {
        target = 0.65
      }
    }
  }
}
```

### Update Policy

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source     = "../modules/compute-vm"
  project_id = var.project_id
  name       = "nginx-template"
  zone       = "europe-west1-b"
  tags       = ["http-server", "ssh"]
  network_interfaces = [{
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
    nat        = false
    addresses  = null
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "../modules/compute_mig"
  project_id        = "my-project"
  location          = "europe-west1-b"
  name              = "mig-test"
  target_size       = 3
  instance_template = module.nginx-template.template.self_link
  update_policy = {
    minimal_action = "REPLACE"
    type           = "PROACTIVE"
    min_ready_sec  = 30
    max_surge = {
      fixed = 1
    }
  }
}
```

### Stateful MIGs - MIG Config

Stateful MIGs have some limitations documented [here](https://cloud.google.com/compute/docs/instance-groups/configuring-stateful-migs#limitations). Enforcement of these requirements is the responsibility of users of this module.

You can configure a disk defined in the instance template to be stateful  for all instances in the MIG by configuring in the MIG's stateful policy, using the `stateful_disk_mig` variable. Alternatively, you can also configure stateful persistent disks individually per instance of the MIG by setting the `stateful_disk_instance` variable. A discussion on these scenarios can be found in the [docs](https://cloud.google.com/compute/docs/instance-groups/configuring-stateful-disks-in-migs).

An example using only the configuration at the MIG level can be seen below.

Note that when referencing the stateful disk, you use `device_name` and not `disk_name`. Specifying an existing disk in the template (and stateful config) only allows a single instance to be managed by the MIG, typically coupled with an autohealing policy (shown in the examples above).

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source        = "../modules/compute-vm"
  project_id    = "my-prj"
  name          = "nginx-template"
  zone          = "europe-west8-b"
  tags          = ["http-server", "ssh"]
  instance_type = "e2-small"
  network_interfaces = [{
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  attached_disks = [{
    source_type = "attach"
    name        = "data-1"
    size        = 10
    source      = "test-data-1"
  }]
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "../modules/compute_mig"
  project_id        = "my-prj"
  location          = "europe-west8-b"
  name              = "mig-test-2"
  target_size       = 1
  instance_template = module.nginx-template.template.self_link
  stateful_disks = {
    data-1 = false
  }
}
```

### Stateful MIGs - Instance Config

Here is an example defining the stateful config at the instance level. As in the example above, specifying an existing disk in the template (and stateful config) only allows a single instance to be managed by the MIG, typically coupled with an autohealing policy (shown in the examples above).

```hcl
module "cos-nginx" {
  source = "../modules/cloud-config-container/nginx"
}

module "nginx-template" {
  source        = "../modules/compute-vm"
  project_id    = "my-prj"
  name          = "nginx-template"
  zone          = "europe-west8-b"
  tags          = ["http-server", "ssh"]
  instance_type = "e2-small"
  network_interfaces = [{
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
  }]
  boot_disk = {
    initialize_params = {
      image = "projects/cos-cloud/global/images/family/cos-stable"
    }
  }
  attached_disks = [{
    source_type = "attach"
    name        = "data-1"
    size        = 10
    source      = "test-data-1"
  }]
  create_template = true
  metadata = {
    user-data = module.cos-nginx.cloud_config
  }
}

module "nginx-mig" {
  source            = "./fabric/modules/compute_mig"
  project_id        = "my-prj"
  location          = "europe-west8-b"
  name              = "mig-test"
  instance_template = module.nginx-template.template.self_link
  stateful_config = {
    instance-1 = {
      minimal_action                 = "NONE",
      most_disruptive_allowed_action = "REPLACE"
      preserved_state = {
        disks = {
          data-1 = {
            source = "projects/my-prj/zones/europe-west8-b/disks/test-data-1"
          }
        }
        metadata = {
          foo = "bar"
        }
      }
    }
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| all\_instances\_config | Metadata and labels set to all instances in the group. | <pre>object({<br>    labels   = optional(map(string))<br>    metadata = optional(map(string))<br>  })</pre> | `null` | no |
| auto\_healing\_policies | Auto-healing policies for this group. | <pre>object({<br>    health_check      = optional(string)<br>    initial_delay_sec = number<br>  })</pre> | `null` | no |
| autoscaler\_config | Optional autoscaler configuration. | <pre>object({<br>    max_replicas    = number<br>    min_replicas    = number<br>    cooldown_period = optional(number)<br>    mode            = optional(string) # OFF, ONLY_UP, ON<br>    scaling_control = optional(object({<br>      down = optional(object({<br>        max_replicas_fixed   = optional(number)<br>        max_replicas_percent = optional(number)<br>        time_window_sec      = optional(number)<br>      }))<br>      in = optional(object({<br>        max_replicas_fixed   = optional(number)<br>        max_replicas_percent = optional(number)<br>        time_window_sec      = optional(number)<br>      }))<br>    }), {})<br>    scaling_signals = optional(object({<br>      cpu_utilization = optional(object({<br>        target                = number<br>        optimize_availability = optional(bool)<br>      }))<br>      load_balancing_utilization = optional(object({<br>        target = number<br>      }))<br>      metrics = optional(list(object({<br>        name                       = string<br>        type                       = optional(string) # GAUGE, DELTA_PER_SECOND, DELTA_PER_MINUTE<br>        target_value               = optional(number)<br>        single_instance_assignment = optional(number)<br>        time_series_filter         = optional(string)<br>      })))<br>      schedules = optional(list(object({<br>        duration_sec          = number<br>        name                  = string<br>        min_required_replicas = number<br>        cron_schedule         = string<br>        description           = optional(bool)<br>        timezone              = optional(string)<br>        disabled              = optional(bool)<br>      })))<br>    }), {})<br>  })</pre> | `null` | no |
| default\_version\_name | Name used for the default version. | `string` | `"default"` | no |
| description | Optional description used for all resources managed by this module. | `string` | `"Terraform managed."` | no |
| distribution\_policy | DIstribution policy for regional MIG. | <pre>object({<br>    target_shape = optional(string)<br>    zones        = optional(list(string))<br>  })</pre> | `null` | no |
| health\_check\_config | Optional auto-created health check configuration, use the output self-link to set it in the auto healing policy. Refer to examples for usage. | <pre>object({<br>    check_interval_sec  = optional(number)<br>    description         = optional(string, "Terraform managed.")<br>    enable_logging      = optional(bool, false)<br>    healthy_threshold   = optional(number)<br>    timeout_sec         = optional(number)<br>    unhealthy_threshold = optional(number)<br>    grpc = optional(object({<br>      port               = optional(number)<br>      port_name          = optional(string)<br>      port_specification = optional(string) # USE_FIXED_PORT USE_NAMED_PORT USE_SERVING_PORT<br>      service_name       = optional(string)<br>    }))<br>    http = optional(object({<br>      host               = optional(string)<br>      port               = optional(number)<br>      port_name          = optional(string)<br>      port_specification = optional(string) # USE_FIXED_PORT USE_NAMED_PORT USE_SERVING_PORT<br>      proxy_header       = optional(string)<br>      request_path       = optional(string)<br>      response           = optional(string)<br>    }))<br>    http2 = optional(object({<br>      host               = optional(string)<br>      port               = optional(number)<br>      port_name          = optional(string)<br>      port_specification = optional(string) # USE_FIXED_PORT USE_NAMED_PORT USE_SERVING_PORT<br>      proxy_header       = optional(string)<br>      request_path       = optional(string)<br>      response           = optional(string)<br>    }))<br>    https = optional(object({<br>      host               = optional(string)<br>      port               = optional(number)<br>      port_name          = optional(string)<br>      port_specification = optional(string) # USE_FIXED_PORT USE_NAMED_PORT USE_SERVING_PORT<br>      proxy_header       = optional(string)<br>      request_path       = optional(string)<br>      response           = optional(string)<br>    }))<br>    tcp = optional(object({<br>      port               = optional(number)<br>      port_name          = optional(string)<br>      port_specification = optional(string) # USE_FIXED_PORT USE_NAMED_PORT USE_SERVING_PORT<br>      proxy_header       = optional(string)<br>      request            = optional(string)<br>      response           = optional(string)<br>    }))<br>    ssl = optional(object({<br>      port               = optional(number)<br>      port_name          = optional(string)<br>      port_specification = optional(string) # USE_FIXED_PORT USE_NAMED_PORT USE_SERVING_PORT<br>      proxy_header       = optional(string)<br>      request            = optional(string)<br>      response           = optional(string)<br>    }))<br>  })</pre> | `null` | no |
| instance\_template | Instance template for the default version. | `string` | n/a | yes |
| location | Compute zone or region. | `string` | n/a | yes |
| name | Managed group name. | `string` | n/a | yes |
| named\_ports | Named ports. | `map(number)` | `null` | no |
| project\_id | Project id. | `string` | n/a | yes |
| stateful\_config | Stateful configuration for individual instances. | <pre>map(object({<br>    minimal_action          = optional(string)<br>    most_disruptive_action  = optional(string)<br>    remove_state_on_destroy = optional(bool)<br>    preserved_state = optional(object({<br>      disks = optional(map(object({<br>        source                      = string<br>        delete_on_instance_deletion = optional(bool)<br>        read_only                   = optional(bool)<br>      })))<br>      metadata = optional(map(string))<br>    }))<br>  }))</pre> | `{}` | no |
| stateful\_disks | Stateful disk configuration applied at the MIG level to all instances, in device name => on permanent instance delete rule as boolean. | `map(bool)` | `{}` | no |
| stateful\_internal\_ip | When creating a MIG, to specify which IP addresses in network interfaces from the instance template should be stateful. | <pre>map(object({<br>    interface_name = string<br>    delete_rule    = string<br>  }))</pre> | `{}` | no |
| target\_pools | Optional list of URLs for target pools to which new instances in the group are added. | `list(string)` | `[]` | no |
| target\_size | Group target size, leave null when using an autoscaler. | `number` | `null` | no |
| update\_policy | Update policy. Minimal action and type are required. | <pre>object({<br>    minimal_action = string<br>    type           = string<br>    max_surge = optional(object({<br>      fixed   = optional(number)<br>      percent = optional(number)<br>    }))<br>    max_unavailable = optional(object({<br>      fixed   = optional(number)<br>      percent = optional(number)<br>    }))<br>    min_ready_sec                = optional(number)<br>    most_disruptive_action       = optional(string)<br>    regional_redistribution_type = optional(string)<br>    replacement_method           = optional(string)<br>  })</pre> | `null` | no |
| versions | Additional application versions, target\_size is optional. | <pre>map(object({<br>    instance_template = string<br>    target_size = optional(object({<br>      fixed   = optional(number)<br>      percent = optional(number)<br>    }))<br>  }))</pre> | `{}` | no |
| wait\_for\_instances | Wait for all instances to be created/updated before returning. | <pre>object({<br>    enabled = bool<br>    status  = optional(string)<br>  })</pre> | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| autoscaler | Auto-created autoscaler resource. |
| group\_manager | Instance group resource. |
| health\_check | Auto-created health-check resource. |
| id | Fully qualified group manager id. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
