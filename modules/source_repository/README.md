# Google Cloud Source Repository Module

This module allows managing a single Cloud Source Repository, including IAM bindings and basic Cloud Build triggers.

## Examples

### Repository with Cloud Build trigger

```hcl
module "repo" {
  source     = "./fabric/modules/source-repository"
  project_id = "my-project"
  triggers = {
    foo = {
      filename        = "ci/workflow-foo.yaml"
      included_files  = ["**/*tf"]
      service_account = null
      substitutions = {
        BAR = 1
      }
      template = {
        branch_name = "main"
        project_id  = null
        tag_name    = null
      }
    }
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| location | The Cloud Build location for the trigger. | `string` | n/a | yes |
| project\_id | Project used for resources. | `string` | n/a | yes |
| triggers | Cloud Build triggers. | <pre>map(object({<br>    filename        = string<br>    included_files  = list(string)<br>    service_account = string<br>    substitutions   = map(string)<br>    description     = string<br>    template = object({<br>      branch_name = string<br>      project_id  = string<br>      tag_name    = string<br>      repo_name   = string<br>    })<br>    git_file_source = object({<br>      path      = string<br>      repo_type = string<br>    })<br>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cloud\_build\_triggers | Details of the Cloud Build triggers. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
