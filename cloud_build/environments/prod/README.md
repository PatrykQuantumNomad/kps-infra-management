<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| address\_type | n/a | `string` | `"INTERNAL"` | no |
| alloc\_range\_address | IP Address Range to be determined in the in the VPC Private Service IP Allocation | `string` | n/a | yes |
| allocation\_prefix\_length | Prefix length to be determined in the in the VPC Private Service IP Allocation | `string` | n/a | yes |
| cb\_prefix\_length | The prefix length used for Cloud Build within the worker pool. | `string` | n/a | yes |
| data\_ar\_bucket | The GCS bucket where the Artifact Registry configuration is stored. | `string` | n/a | yes |
| data\_ar\_bucket\_prefix | The GCS bucket prefix where the Artifact Registry configuration is stored. | `string` | n/a | yes |
| data\_ar\_public\_bucket | The GCS bucket where the public Artifact Registry configuration is stored. | `string` | n/a | yes |
| data\_ar\_public\_bucket\_prefix | The GCS bucket prefix where the public Artifact Registry configuration is stored. | `string` | n/a | yes |
| data\_bastion\_bucket | The GCS bucket where the Bastion Host state. | `string` | n/a | yes |
| data\_bastion\_bucket\_prefix | The GCS bucket prefix where the Bastion Host state folder. | `string` | n/a | yes |
| data\_certs\_bucket | The GCS bucket where the Certs configuration is stored. | `string` | n/a | yes |
| data\_certs\_bucket\_prefix | The GCS bucket prefix where the Certs configuration is stored. | `string` | n/a | yes |
| data\_es\_man\_bucket | TF state GCS bucket for external secrets management | `string` | n/a | yes |
| data\_es\_man\_bucket\_prefix | Folder for the GCS bucket for external secrets management | `string` | n/a | yes |
| data\_helm\_repo\_bucket | The GCS bucket where the Helm repo configuration is stored. | `string` | n/a | yes |
| data\_helm\_repo\_bucket\_prefix | The GCS bucket prefix where the Helm repo configuration is stored. | `string` | n/a | yes |
| data\_ingress\_bucket | The GCS bucket where the Ingress configuration is stored. | `string` | n/a | yes |
| data\_ingress\_bucket\_prefix | The GCS bucket prefix where the Ingress configuration is stored. | `string` | n/a | yes |
| data\_kc\_bucket | TF state GCS bucket for Keycloak | `string` | n/a | yes |
| data\_kc\_bucket\_prefix | Folder for the GCS bucket for Keycloak | `string` | n/a | yes |
| data\_kc\_man\_bucket | TF state GCS bucket for Keycloak management | `string` | n/a | yes |
| data\_kc\_man\_bucket\_prefix | Folder for the GCS bucket for Keycloak management | `string` | n/a | yes |
| data\_prom\_stack\_bucket | TF state GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| data\_prom\_stack\_bucket\_prefix | Folder for the GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| data\_sql\_server\_assistant\_bucket | The GCS bucket where the Cloud SQL SQL Server state is. | `string` | n/a | yes |
| data\_sql\_server\_assistant\_bucket\_prefix | The GCS bucket prefix where the Cloud SQL SQL Server state folder is. | `string` | n/a | yes |
| data\_vpc\_bucket | The GCS bucket where the VPC configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket\_prefix | The GCS bucket prefix where the VPC configuration is stored. | `string` | n/a | yes |
| peering\_export\_custom\_routes | Set this value True if you want to export the custom routes from the VPC to the Service Provider Network | `bool` | n/a | yes |
| peering\_import\_custom\_routes | Set this value True if you want to import the custom routes from the VPC to the Service Provider Network | `bool` | n/a | yes |
| project\_id | Google Cloud project ID to used to created the Cloud Build triggers. | `string` | n/a | yes |
| purpose | n/a | `string` | `"VPC_PEERING"` | no |
| region | The Cloud Build region for the trigger. | `string` | n/a | yes |
| reserved\_peering\_ranges | Reserved IP Allocated ranges for the NewtworkingServicesConnection API. This must include the workerpool\_range name and other ranges that already exists in the existing connection | `list(string)` | n/a | yes |
| wp\_disk\_size | n/a | `number` | `"100"` | no |
| wp\_machine\_type | The machine type for the worker pool | `string` | n/a | yes |
| wp\_name | The name of the worker pool | `string` | n/a | yes |
| wp\_range\_name | IP Range for the Private Access Connection for the Cloud Build reservation | `string` | n/a | yes |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->