<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| acme\_url\_server | ACME URL server, where the certificates are generated and signed (if apply). | `string` | n/a | yes |
| chart | Chart name to be installed. | `string` | n/a | yes |
| cluster\_issuer\_name | Name of ClusterIssuer. | `string` | n/a | yes |
| namespace | The namespace to install the release into. | `string` | n/a | yes |
| release\_name | Release name. | `string` | n/a | yes |
| release\_version | Specify the exact chart version to install. | `string` | n/a | yes |
| repository | Repository URL where to locate the requested chart. | `string` | n/a | yes |
| self\_signed\_cluster\_issuer\_name | Name of Self-signed ClusterIssuer. | `string` | n/a | yes |
| values | List of values in raw yaml to pass to helm. Values will be merged, in order, as Helm does with multiple -f options. | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| cluster\_issuer | Name of ClusterIssuer |
| self\_signed\_cluster\_issuer | Name of Self-signed ClusterIssuer |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->