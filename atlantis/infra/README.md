<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| atlantis\_config\_path | Path to atlantis repo config file. | `string` | n/a | yes |
| atlantis\_data\_dir | Atlantis data directory. | `string` | n/a | yes |
| atlantis\_default\_tf\_version | Default Terraform version to use with Atlantis. | `string` | n/a | yes |
| atlantis\_image | Atlantis image to use. | `string` | n/a | yes |
| atlantis\_port | Atlantis server port to bind to. | `number` | n/a | yes |
| atlantis\_repo\_allow\_list | Atlantis requires you to specify an allowlist of repositories it will accept webhooks from. | `list(string)` | n/a | yes |
| bitbucket\_ip\_ranges\_ip4 | List of IP4 range for BitBucket to used as a whitelist. | `list(string)` | n/a | yes |
| bitbucket\_ip\_ranges\_ip6 | List of IP6 range for BitBucket to used as a whitelist. | `list(string)` | n/a | yes |
| block\_project\_ssh\_keys\_enabled | Blocks the use of project-wide publich SSH keys | `bool` | `false` | no |
| boot\_disk\_name | Field that carries the boot disk name | `string` | n/a | yes |
| boot\_disk\_size | Field that carries the boot disk size | `number` | n/a | yes |
| compute\_instance\_service\_account | Field that carries the name of the service account used within Atlantis compute instance | `string` | n/a | yes |
| data\_disk\_backup\_policy\_day | Field that carries the backup day of execution | `string` | n/a | yes |
| data\_disk\_backup\_policy\_retention\_max\_days | Maximum age of the snapshot that is allowed to be kept. | `number` | n/a | yes |
| data\_disk\_backup\_policy\_time | Field that carries the backup time of execution | `string` | n/a | yes |
| data\_vpc\_bucket | The GCS bucket where the VPC configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket\_prefix | The GCS bucket prefix where the VPC configuration is stored. | `string` | n/a | yes |
| disk\_name | Field that carries the disk name | `string` | n/a | yes |
| disk\_size | Field that carries the disk size | `number` | n/a | yes |
| enable\_oslogin | Enables OS Login service on the VM | `bool` | `false` | no |
| enforce\_security\_policy | Enforce security policy. | `bool` | `true` | no |
| environment | The deployment environment. | `string` | n/a | yes |
| glb\_hc\_healthy\_threshold | Field that carries the healthcheck healthy threshold | `number` | n/a | yes |
| glb\_hc\_interval | Field that carries the healthcheck interval | `number` | n/a | yes |
| glb\_hc\_timeout | Field that carries the healthcheck timeout | `number` | n/a | yes |
| glb\_hc\_unhealthy\_threshold | Field that carries the healthcheck unhealthy threshold | `number` | n/a | yes |
| glb\_security\_policy\_name | Field that carries the Cloud armor policy name | `string` | n/a | yes |
| glb\_security\_policy\_name\_iap | Field that carries the Cloud armor IAP policy name | `string` | n/a | yes |
| google\_logging\_enabled | Enable Google Cloud Logging | `bool` | `true` | no |
| google\_logging\_use\_fluentbit | Enable Google Cloud Logging using Fluent Bit | `bool` | `false` | no |
| google\_monitoring\_enabled | Enable Google Cloud Monitoring | `bool` | `true` | no |
| group | User group that has access to workstation cluster and config. | `string` | n/a | yes |
| iap | Identity-Aware Proxy for Atlantis in the LB. | <pre>object({<br>    app_title          = optional(string, "Atlantis Application")<br>    oauth2_client_name = optional(string, "Ops Client")<br>    email              = optional(string)<br>  })</pre> | `{}` | no |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| instance\_group\_name | Field that carries the instance group name | `string` | n/a | yes |
| instance\_group\_port\_name | Field that carries the instance group port name | `string` | n/a | yes |
| instance\_script\_path | Path to the instance details script. The script is used to retrieve info about the instance. | `string` | n/a | yes |
| project\_id | Google Cloud project ID to use. | `string` | n/a | yes |
| region | The region where to deploy Atlantis Compute VM | `string` | n/a | yes |
| service\_account\_roles | Field that carries the list of roles to be mapped to the service account | `list(string)` | n/a | yes |
| short\_region | The short name version of the region where to deploy Atlantis Compute VM | `string` | n/a | yes |
| template\_machine\_type | Field that carries the machine type to be used while creating new instances | `string` | n/a | yes |
| template\_name | Field that carries the template name prefix | `string` | n/a | yes |
| working\_path | The absolute path where Terragrunt runs Terraform commands. | `string` | n/a | yes |
| zone | Compute zone. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| atlantis\_vm\_details | The details of the running instance |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->