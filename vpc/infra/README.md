<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| atlantis\_domain | Field that carries a domains that must be created as A records within a GCP dns zone. | `string` | n/a | yes |
| atlantis\_ingress\_ip\_name | Field that carries the Atlantis ingress IP reserved. | `string` | n/a | yes |
| atlantis\_zone | Field that carries the DNS Zone where the A redords is going to be created. | `string` | n/a | yes |
| egress\_ip\_name | Field that carries the egress IP reserverd. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| gke\_ingress\_ip\_name | Field that carries the GKE ingress IP reserved. | `string` | n/a | yes |
| gke\_internal\_ingress\_ip\_name | Field that carries the GKE internal ingress IP reserved. | `string` | n/a | yes |
| kubert\_gke\_master\_cidr\_block | The IP address range of the GKE cluster control plane. It must have a /28 prefix | `string` | n/a | yes |
| primary\_subnet\_name | Name of the primary subnet to be used for most resource deployments. | `string` | n/a | yes |
| private\_pool\_address\_range | Cloud build private pool IP range | `string` | n/a | yes |
| private\_pool\_peering\_vpc\_name | Name of the private pool peering VPC | `string` | n/a | yes |
| project\_id | Google Cloud project ID to use. | `string` | n/a | yes |
| region | The primary region for a subnet. | `string` | n/a | yes |
| region\_secondary | The secondary region for a subnet. | `string` | n/a | yes |
| short\_region | The short name version of the primary region. | `string` | n/a | yes |
| short\_region\_secondary | The short name version of the secondary region. | `string` | n/a | yes |
| subnets | Subnet configuration. | <pre>list(object({<br>    name                  = string<br>    ip_cidr_range         = string<br>    region                = string<br>    description           = optional(string)<br>    enable_private_access = optional(bool, true)<br>    flow_logs_config = optional(object({<br>      aggregation_interval = optional(string)<br>      filter_expression    = optional(string)<br>      flow_sampling        = optional(number)<br>      metadata             = optional(string)<br>      # only if metadata == "CUSTOM_METADATA"<br>      metadata_fields = optional(list(string))<br>    }))<br>    ipv6 = optional(object({<br>      access_type = optional(string, "INTERNAL")<br>      # this field is marked for internal use in the API documentation<br>      # enable_private_access = optional(string)<br>    }))<br>    secondary_ip_ranges = optional(map(string))<br><br>    iam = optional(map(list(string)), {})<br>    iam_bindings = optional(map(object({<br>      role    = string<br>      members = list(string)<br>      condition = optional(object({<br>        expression  = string<br>        title       = string<br>        description = optional(string)<br>      }))<br>    })), {})<br>    iam_bindings_additive = optional(map(object({<br>      member = string<br>      role   = string<br>      condition = optional(object({<br>        expression  = string<br>        title       = string<br>        description = optional(string)<br>      }))<br>    })), {})<br>  }))</pre> | `[]` | no |
| vpc\_name | VPC name | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| atlantis\_domain | Atlantis domain. |
| atlantis\_ip | Atlantis IP. |
| firewall\_default\_rules | Default firewall rules. |
| gke\_ingress\_ip | IP used by GKE ingress nginx controller. |
| gke\_internal\_ingress\_ip | IP used by GKE interanl load balancer. |
| kubert\_gke\_master\_cidr\_block | GKE cluster control plan IP range. |
| private\_pool\_peering\_vpc\_id | Fully qualified network id for cloud build private pool VPC. |
| private\_pool\_peering\_vpc\_name | Name of the network for cloud build private pool VPC. |
| subnet\_secondary\_ranges | Secondary IP ranges for Subnets |
| vpc\_id | Fully qualified network id. |
| vpc\_name | Name of the network. |
| vpc\_subnet\_ids | Map of subnet IDs keyed by name. |
| worker\_pool\_cidr | The IP ranges for the worker pool. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
