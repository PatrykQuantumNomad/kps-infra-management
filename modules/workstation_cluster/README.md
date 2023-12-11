# Workstation cluster

This module allows to create a workstation cluster with associated workstation configs and workstations. In addition to this it allows to set up IAM bindings for the workstation configs and the workstations.

## Simple example

Simple example showing how to create a cluster with publicly accessible workstations using the default base image.

```hcl
module "workstation-cluster" {
  source     = "../modules/workstation-cluster"
  project_id = var.project_id
  id         = "my-workstation-cluster"
  location   = var.region
  network_config = {
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
  }
  workstation_configs = {
    my-workstation-config = {
      workstations = {
        my-workstation = {
          labels = {
            team = "my-team"
          }
        }
      }
    }
  }
}
```

## Private cluster

Example showing how to create a cluster with a privately accessible workstation using the default base image.

```hcl
module "workstation-cluster" {
  source     = "../modules/workstation-cluster"
  project_id = var.project_id
  id         = "my-workstation-cluster"
  location   = var.region
  network_config = {
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
  }
  private_cluster_config = {
    enable_private_endpoint = true
  }
  workstation_configs = {
    my-workstation-config = {
      workstations = {
        my-workstation = {
          labels = {
            team = "my-team"
          }
        }
      }
    }
  }
}
```

## Custom image

Example showing how to create a cluster with publicly accesible workstation that run a custom image.

```hcl
module "workstation-cluster" {
  source     = "../modules/workstation-cluster"
  project_id = var.project_id
  id         = "my-workstation-cluster"
  location   = var.region
  network_config = {
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
  }
  workstation_configs = {
    my-workstation-config = {
      container = {
        image = "repo/my-image:v10.0.0"
        args  = ["--arg1", "value1", "--arg2", "value2"]
        env = {
          VAR1 = "VALUE1"
          VAR2 = "VALUE2"
        }
        working_dir = "/my-dir"
      }
      workstations = {
        my-workstation = {
          labels = {
            team = "my-team"
          }
        }
      }
    }
  }

```

## IAM

Example showing how to grant IAM roles on the workstation configuration or workstation.

```hcl
module "workstation-cluster" {
  source     = "../modules/workstation-cluster"
  project_id = var.project_id
  id         = "my-workstation-cluster"
  location   = var.region
  network_config = {
    network    = var.vpc.self_link
    subnetwork = var.subnet.self_link
  }
  workstation_configs = {
    my-workstation-config = {
      workstations = {
        my-workstation = {
          labels = {
            team = "my-team"
          }
          iam = {
            "roles/workstations.user" = ["user:user1@my-org.com"]
          }
        }
      }
      iam = {
        "roles/viewer" = ["group:group1@my-org.com"]
      }
      iam_bindings = {
        workstations-config-viewer = {
          role    = "roles/viewer"
          members = ["group:group2@my-org.com"]
          condition = {
            title      = "limited-access"
            expression = "resource.name.startsWith('my-')"
          }
        }
      }
      iam_bindings_additive = {
        workstations-config-editor = {
          role   = "roles/editor"
          member = "group:group3@my-org.com"
          condition = {
            title      = "limited-access"
            expression = "resource.name.startsWith('my-')"
          }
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
| annotations | Workstation cluster annotations. | `map(string)` | `{}` | no |
| display\_name | Display name. | `string` | `null` | no |
| domain | Domain. | `string` | `null` | no |
| id | Workstation cluster ID. | `string` | n/a | yes |
| labels | Workstation cluster labels. | `map(string)` | `{}` | no |
| location | Location. | `string` | `null` | no |
| network\_config | Network configuration. | <pre>object({<br>    network    = string<br>    subnetwork = string<br>  })</pre> | n/a | yes |
| private\_cluster\_config | Private cluster config. | <pre>object({<br>    enable_private_endpoint = optional(bool, false)<br>    allowed_projects        = optional(list(string))<br>  })</pre> | `{}` | no |
| project\_id | Cluster ID. | `string` | n/a | yes |
| workstation\_configs | Workstation configurations. | <pre>map(object({<br>    annotations = optional(map(string))<br>    container = optional(object({<br>      image       = optional(string)<br>      command     = optional(list(string), [])<br>      args        = optional(list(string), [])<br>      working_dir = optional(string)<br>      env         = optional(map(string), {})<br>      run_as_user = optional(string)<br>    }))<br>    display_name       = optional(string)<br>    enable_audit_agent = optional(bool)<br>    encryption_key = optional(object({<br>      kms_key                 = string<br>      kms_key_service_account = string<br>    }))<br>    gce_instance = optional(object({<br>      machine_type                 = optional(string)<br>      service_account              = optional(string)<br>      service_account_scopes       = optional(list(string), [])<br>      pool_size                    = optional(number)<br>      boot_disk_size_gb            = optional(number)<br>      tags                         = optional(list(string))<br>      disable_public_ip_addresses  = optional(bool, false)<br>      enable_nested_virtualization = optional(bool, false)<br>      shielded_instance_config = optional(object({<br>        enable_secure_boot          = optional(bool, false)<br>        enable_vtpm                 = optional(bool, false)<br>        enable_integrity_monitoring = optional(bool, false)<br>      }))<br>      enable_confidential_compute = optional(bool, false)<br>      accelerators = optional(list(object({<br>        type  = optional(string)<br>        count = optional(number)<br>      })), [])<br>    }))<br>    iam = optional(map(list(string)), {})<br>    iam_bindings = optional(map(object({<br>      role    = string<br>      members = list(string)<br>    })), {})<br>    iam_bindings_additive = optional(map(object({<br>      role   = string<br>      member = string<br>    })), {})<br>    idle_timeout = optional(string)<br>    labels       = optional(map(string))<br>    persistent_directories = optional(list(object({<br>      mount_path = optional(string)<br>      gce_pd = optional(object({<br>        size_gb         = optional(number)<br>        fs_type         = optional(string)<br>        disk_type       = optional(string)<br>        source_snapshot = optional(string)<br>        reclaim_policy  = optional(string)<br>      }))<br>    })), [])<br>    running_timeout = optional(string)<br>    replica_zones   = optional(list(string))<br>    workstations = optional(map(object({<br>      annotations  = optional(map(string))<br>      display_name = optional(string)<br>      env          = optional(map(string))<br>      iam          = optional(map(list(string)), {})<br>      iam_bindings = optional(map(object({<br>        role    = string<br>        members = list(string)<br>      })), {})<br>      iam_bindings_additive = optional(map(object({<br>        role   = string<br>        member = string<br>      })), {})<br>      labels = optional(map(string))<br>    })), {})<br>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| cluster\_hostname | Cluster hostname. |
| id | Workstation cluster id. |
| service\_attachment\_uri | Workstation service attachment URI. |
| workstation\_configs | Workstation configurations. |
| workstations | Workstations. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->