<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cloud\_build\_ssh\_key\_secret\_name | Secret name of for the SSH key that is to be used with Cloud Build. | `string` | n/a | yes |
| data\_vpc\_bucket | The GCS bucket where the VPC configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket\_prefix | The GCS bucket prefix where the VPC configuration is stored. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| google\_logging\_enabled | Enable Google Cloud Logging | `bool` | `true` | no |
| google\_monitoring\_enabled | Enable Google Cloud Monitoring | `bool` | `true` | no |
| instance\_type | Instance type. | `string` | n/a | yes |
| members | List of IAM resources to allow access to the bastion host | `list(string)` | n/a | yes |
| project\_id | Google Cloud project ID to use. | `string` | n/a | yes |
| region | The region where to deploy Atlantis Compute VM | `string` | n/a | yes |
| service\_account\_name | Account ID for the service account | `string` | n/a | yes |
| service\_account\_roles | List of IAM roles to assign to the service account. | `list(string)` | n/a | yes |
| short\_region | The short name version of the region where to deploy Atlantis Compute VM | `string` | n/a | yes |
| zone | Compute zone. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| bastion\_ip | IP of the Bastion host Compute VM |
| bastion\_kubectl\_command | kubectl command using the local proxy once the bastion\_ssh command is running |
| bastion\_name | Name of the bastion host |
| bastion\_ssh | gcloud command to ssh |
| bastion\_ssh\_command | gcloud command to ssh and port forward to the bastion host command |
| bastion\_zone | Location of bastion host |
| cloud\_build\_ssh\_key\_secret\_name | Id of the Google Cloud secret that contains the SSH key to be used by Cloud Build. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->