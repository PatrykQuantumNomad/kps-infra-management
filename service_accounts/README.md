# TC Google Access Management

## Deploy
Use developer tools, start the container with:

```zsh
make docker_run
```

With in the container log into GCP.

```zsh
gcloud auth application-default login --no-launch-browser --project tcinc-dev
```

Execute TerraGrunt plan and apply.

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| atlantis\_service\_account | Service account used by Atlantis to execute Terraform. | `string` | n/a | yes |
| group\_key | The email for the DevOps group. | `string` | n/a | yes |
| group\_managers | List of group managers. | `list(string)` | n/a | yes |
| group\_members\_roles | List of group members with their roles | <pre>list(object({<br>    member = string<br>    roles  = list(string)<br>  }))</pre> | n/a | yes |
| project\_id | Google Cloud Project ID | `string` | n/a | yes |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
