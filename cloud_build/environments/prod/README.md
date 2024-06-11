<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| data\_ar\_bucket | The GCS bucket where the Artifact Registry configuration is stored. | `string` | n/a | yes |
| data\_ar\_bucket\_prefix | The GCS bucket prefix where the Artifact Registry configuration is stored. | `string` | n/a | yes |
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
| data\_vpc\_bucket | The GCS bucket where the VPC configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket\_prefix | The GCS bucket prefix where the VPC configuration is stored. | `string` | n/a | yes |
| project\_id | Google Cloud project ID to used to created the Cloud Build triggers. | `string` | n/a | yes |
| region | The Cloud Build region for the trigger. | `string` | n/a | yes |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->