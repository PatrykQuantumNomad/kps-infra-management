<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| atlantis\_domain | Field that carries a domains that must be created as A records within a GCP dns zone. | `string` | n/a | yes |
| atlantis\_zone | Field that carries the DNS Zone where the A redords is going to be created. | `string` | n/a | yes |
| egress\_ip\_name | Field that carries the egress IP reserverd. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| group | User group that has access to workstation cluster and config. | `string` | n/a | yes |
| ingress\_ip\_name | Field that carries the ingress IP reserved. | `string` | n/a | yes |
| project\_id | Google Cloud project ID to use. | `string` | n/a | yes |
| region | The primary region for a subnet. | `string` | n/a | yes |
| region\_range | CDIR range for the primary region subnet | `string` | n/a | yes |
| region\_secondary | The secondary region for a subnet. | `string` | n/a | yes |
| region\_secondary\_range | CDIR range for the secondary region subnet | `string` | n/a | yes |
| short\_region | The short name version of the primary region. | `string` | n/a | yes |
| short\_region\_secondary | The short name version of the secondary region. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| atlantis\_domain | Atlantis domain. |
| atlantis\_ip | Atlantis IP. |
| firewall\_default\_rules | Default firewall rules. |
| vpc\_id | Fully qualified network id. |
| vpc\_subnet\_ids | Map of subnet IDs keyed by name. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
