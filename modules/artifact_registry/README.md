# Google Cloud Artifact Registry Module

This module simplifies the creation of repositories using Google Cloud Artifact Registry.

## Standard Repository

```hcl
module "docker_artifact_registry" {
  source     = "../modules/artifact-registry"
  project_id = "myproject"
  location   = "europe-west1"
  name       = "myregistry"
  format     = { docker = { standard = {} } }
  iam = {
    "roles/artifactregistry.admin" = ["group:cicd@example.com"]
  }
}
```

## Remote and Virtual Repositories

```hcl

module "registry-local" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "local"
  format = {
    python = {
      standard = true
    }
  }
}

module "registry-remote" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "remote"
  format = {
    python = {
      remote = {
        public_repository = "PYPI"
      }
    }
  }
}

module "registry-virtual" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "virtual"
  format = {
    python = {
      virtual = {
        remote = {
          repository = module.registry-remote.id
          priority   = 1
        }
        local = {
          repository = module.registry-local.id
          priority   = 10
        }
      }
    }
  }
}
```

## Additional Docker and Maven Options

```hcl

module "registry-docker" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "docker"
  format = {
    docker = {
      standard = {
        immutable_tags = true
      }
    }
  }
}

module "registry-maven" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "maven"
  format = {
    maven = {
      standard = {
        allow_snapshot_overwrites = true
        version_policy            = "RELEASE"
      }
    }
  }
}
```

## Other Formats

```hcl
module "apt-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "apt-registry"
  format     = { apt = { standard = true } }
}

module "generic-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "generic-registry"
  format     = { generic = { standard = true } }
}

module "go-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "go-registry"
  format     = { go = { standard = true } }
}

module "googet-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "googet-registry"
  format     = { googet = { standard = true } }
}

module "kfp-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "kfp-registry"
  format     = { kfp = { standard = true } }
}

module "npm-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "npm-registry"
  format     = { npm = { standard = true } }
}

module "yum-registry" {
  source     = "../modules/artifact-registry"
  project_id = var.project_id
  location   = var.region
  name       = "yum-registry"
  format     = { yum = { standard = true } }
}
```

## Cleanup Policies

```hcl

module "registry-docker" {
  source                 = "../modules/artifact-registry"
  project_id             = var.project_id
  location               = "europe-west1"
  name                   = "docker-cleanup-policies"
  format                 = { docker = { standard = {} } }
  cleanup_policy_dry_run = false
  cleanup_policies = {
    keep-5-versions = {
      action = "KEEP"
      most_recent_versions = {
        package_name_prefixes = ["test"]
        keep_count            = 5
      }
    }
    keep-tagged-release = {
      action = "KEEP"
      condition = {
        tag_state             = "TAGGED"
        tag_prefixes          = ["release"]
        package_name_prefixes = ["webapp", "mobile"]
      }
    }
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cleanup\_policies | Object containing details about the cleanup policies for an Artifact Registry repository. | <pre>map(object({<br>    action = string<br>    condition = optional(object({<br>      tag_state             = optional(string)<br>      tag_prefixes          = optional(list(string))<br>      older_than            = optional(string)<br>      newer_than            = optional(string)<br>      package_name_prefixes = optional(list(string))<br>      version_name_prefixes = optional(list(string))<br>    }))<br>    most_recent_versions = optional(object({<br>      package_name_prefixes = optional(list(string))<br>      keep_count            = optional(number)<br>    }))<br>  }))</pre> | `null` | no |
| cleanup\_policy\_dry\_run | If true, the cleanup pipeline is prevented from deleting versions in this repository. | `bool` | `null` | no |
| description | An optional description for the repository. | `string` | `"Terraform-managed registry"` | no |
| encryption\_key | The KMS key name to use for encryption at rest. | `string` | `null` | no |
| format | Repository format. | <pre>object({<br>    apt = optional(object({<br>      remote = optional(object({<br>        # custom_repository = optional(string) # still not available in provider<br>        public_repository = string # "BASE path"<br><br>        disable_upstream_validation = optional(bool)<br>        upstream_credentials = optional(object({<br>          username                = string<br>          password_secret_version = string<br>        }))<br>      }))<br>      standard = optional(bool)<br>    }))<br>    docker = optional(object({<br>      remote = optional(object({<br>        public_repository = optional(string)<br>        custom_repository = optional(string)<br><br>        disable_upstream_validation = optional(bool)<br>        upstream_credentials = optional(object({<br>          username                = string<br>          password_secret_version = string<br>        }))<br>      }))<br>      standard = optional(object({<br>        immutable_tags = optional(bool)<br>      }))<br>      virtual = optional(map(object({<br>        repository = string<br>        priority   = number<br>      })))<br>    }))<br>    kfp = optional(object({<br>      standard = optional(bool)<br>    }))<br>    generic = optional(object({<br>      standard = optional(bool)<br>    }))<br>    go = optional(object({<br>      standard = optional(bool)<br>    }))<br>    googet = optional(object({<br>      standard = optional(bool)<br>    }))<br>    maven = optional(object({<br>      remote = optional(object({<br>        public_repository = optional(string)<br>        custom_repository = optional(string)<br><br>        disable_upstream_validation = optional(bool)<br>        upstream_credentials = optional(object({<br>          username                = string<br>          password_secret_version = string<br>        }))<br>      }))<br>      standard = optional(object({<br>        allow_snapshot_overwrites = optional(bool)<br>        version_policy            = optional(string)<br>      }))<br>      virtual = optional(map(object({<br>        repository = string<br>        priority   = number<br>      })))<br>    }))<br>    npm = optional(object({<br>      remote = optional(object({<br>        public_repository = optional(string)<br>        custom_repository = optional(string)<br><br>        disable_upstream_validation = optional(bool)<br>        upstream_credentials = optional(object({<br>          username                = string<br>          password_secret_version = string<br>        }))<br>      }))<br>      standard = optional(bool)<br>      virtual = optional(map(object({<br>        repository = string<br>        priority   = number<br>      })))<br>    }))<br>    python = optional(object({<br>      remote = optional(object({<br>        public_repository = optional(string)<br>        custom_repository = optional(string)<br><br>        disable_upstream_validation = optional(bool)<br>        upstream_credentials = optional(object({<br>          username                = string<br>          password_secret_version = string<br>        }))<br>      }))<br>      standard = optional(bool)<br>      virtual = optional(map(object({<br>        repository = string<br>        priority   = number<br>      })))<br>    }))<br>    yum = optional(object({<br>      remote = optional(object({<br>        # custom_repository = optional(string) # still not available in provider<br>        public_repository = string # "BASE path"<br><br>        disable_upstream_validation = optional(bool)<br>        upstream_credentials = optional(object({<br>          username                = string<br>          password_secret_version = string<br>        }))<br>      }))<br>      standard = optional(bool)<br>    }))<br>  })</pre> | n/a | yes |
| iam | IAM bindings in {ROLE => [MEMBERS]} format. | `map(list(string))` | `{}` | no |
| labels | Labels to be attached to the registry. | `map(string)` | `{}` | no |
| location | Registry location. Use `gcloud beta artifacts locations list' to get valid values.` | `string` | n/a | yes |
| name | Registry name. | `string` | n/a | yes |
| project\_id | Registry project id. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| id | Fully qualified repository id. |
| image\_path | Repository path for images. |
| name | Repository name. |
| repository | Repository object. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
