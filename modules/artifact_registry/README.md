# Google Cloud Artifact Registry Module

This module simplifies the creation of repositories using Google Cloud Artifact Registry.

## Standard Repository

```hcl
module "docker_artifact_registry" {
  source     = "./fabric/modules/artifact-registry"
  project_id = "myproject"
  location   = "europe-west1"
  name       = "myregistry"
  iam = {
    "roles/artifactregistry.admin" = ["group:cicd@example.com"]
  }
}
```

## Remote and Virtual Repositories

```hcl

module "registry-local" {
  source     = "./fabric/modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "local"
  format     = { python = {} }
}

module "registry-remote" {
  source     = "./fabric/modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "remote"
  format     = { python = {} }
  mode       = { remote = true }
}

module "registry-virtual" {
  source     = "./fabric/modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "virtual"
  format     = { python = {} }
  mode = {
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
```

## Additional Docker and Maven Options

```hcl

module "registry-docker" {
  source     = "./fabric/modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "docker"
  format = {
    docker = {
      immutable_tags = true
    }
  }
}

module "registry-maven" {
  source     = "./fabric/modules/artifact-registry"
  project_id = var.project_id
  location   = "europe-west1"
  name       = "maven"
  format = {
    maven = {
      allow_snapshot_overwrites = true
      version_policy            = "RELEASE"
    }
  }
}
```

## Cleanup Policies

```hcl

module "registry-docker" {
  source                 = "./fabric/modules/artifact-registry"
  project_id             = var.project_id
  location               = "europe-west1"
  name                   = "docker-cleanup-policies"
  format                 = { docker = {} }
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
| format | Repository format. | <pre>object({<br>    apt = optional(object({}))<br>    docker = optional(object({<br>      immutable_tags = optional(bool)<br>    }))<br>    kfp = optional(object({}))<br>    go  = optional(object({}))<br>    maven = optional(object({<br>      allow_snapshot_overwrites = optional(bool)<br>      version_policy            = optional(string)<br>    }))<br>    npm    = optional(object({}))<br>    python = optional(object({}))<br>    yum    = optional(object({}))<br>  })</pre> | <pre>{<br>  "docker": {}<br>}</pre> | no |
| iam | IAM bindings in {ROLE => [MEMBERS]} format. | `map(list(string))` | `{}` | no |
| labels | Labels to be attached to the registry. | `map(string)` | `{}` | no |
| location | Registry location. Use `gcloud beta artifacts locations list' to get valid values.` | `string` | n/a | yes |
| mode | Repository mode. | <pre>object({<br>    standard = optional(bool)<br>    remote   = optional(bool)<br>    virtual = optional(map(object({<br>      repository = string<br>      priority   = number<br>    })))<br>  })</pre> | <pre>{<br>  "standard": true<br>}</pre> | no |
| name | Registry name. | `string` | n/a | yes |
| project\_id | Registry project id. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| id | Fully qualified repository id. |
| image\_path | Repository path for images. |
| name | Repository name. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
