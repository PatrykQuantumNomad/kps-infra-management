<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| chart | Chart name to be installed. | `string` | n/a | yes |
| namespace | The namespace to install the release into. | `string` | n/a | yes |
| release\_name | Release name. | `string` | n/a | yes |
| release\_version | Specify the exact chart version to install. | `string` | n/a | yes |
| repository | Repository URL where to locate the requested chart. | `string` | n/a | yes |
| values | List of values in raw yaml to pass to helm. Values will be merged, in order, as Helm does with multiple -f options. | `list(string)` | n/a | yes |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->