# Cloud NAT Module

Simple Cloud NAT management, with optional router creation.

## Basic Example

```hcl
module "nat" {
  source         = "../modules/net-cloudnat"
  project_id     = "my-project"
  region         = "europe-west1"
  name           = "default"
  router_network = "my-vpc"
}
```

## Reserved IPs and custom rules

```hcl
module "addresses" {
  source     = "../modules/net-address"
  project_id = "my-project"
  external_addresses = {
    a1 = { region = "europe-west1" }
    a2 = { region = "europe-west1" }
    a3 = { region = "europe-west1" }
  }
}

module "nat" {
  source         = "../modules/net-cloudnat"
  project_id     = "my-project"
  region         = "europe-west1"
  name           = "nat"
  router_network = "my-vpc"
  addresses = [
    module.addresses.external_addresses["a1"].self_link,
    module.addresses.external_addresses["a3"].self_link
  ]

  config_port_allocation = {
    enable_endpoint_independent_mapping = false
  }

  rules = [
    {
      description = "rule1"
      match       = "destination.ip == '8.8.8.8'"
      source_ips = [
        module.addresses.external_addresses["a2"].self_link
      ]
    }
  ]
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| addresses | Optional list of external address self links. | `list(string)` | `[]` | no |
| config\_port\_allocation | Configuration for how to assign ports to virtual machines. min\_ports\_per\_vm and max\_ports\_per\_vm have no effect unless enable\_dynamic\_port\_allocation is set to 'true'. | <pre>object({<br>    enable_endpoint_independent_mapping = optional(bool, true)<br>    enable_dynamic_port_allocation      = optional(bool, false)<br>    min_ports_per_vm                    = optional(number, 64)<br>    max_ports_per_vm                    = optional(number, 65536)<br>  })</pre> | `{}` | no |
| config\_source\_subnets | Subnetwork configuration (ALL\_SUBNETWORKS\_ALL\_IP\_RANGES, ALL\_SUBNETWORKS\_ALL\_PRIMARY\_IP\_RANGES, LIST\_OF\_SUBNETWORKS). | `string` | `"ALL_SUBNETWORKS_ALL_IP_RANGES"` | no |
| config\_timeouts | Timeout configurations. | <pre>object({<br>    icmp            = optional(number, 30)<br>    tcp_established = optional(number, 1200)<br>    tcp_transitory  = optional(number, 30)<br>    udp             = optional(number, 30)<br>  })</pre> | `{}` | no |
| logging\_filter | Enables logging if not null, value is one of 'ERRORS\_ONLY', 'TRANSLATIONS\_ONLY', 'ALL'. | `string` | `null` | no |
| name | Name of the Cloud NAT resource. | `string` | n/a | yes |
| project\_id | Project where resources will be created. | `string` | n/a | yes |
| region | Region where resources will be created. | `string` | n/a | yes |
| router\_asn | Router ASN used for auto-created router. | `number` | `null` | no |
| router\_create | Create router. | `bool` | `true` | no |
| router\_name | Router name, leave blank if router will be created to use auto generated name. | `string` | `null` | no |
| router\_network | Name of the VPC used for auto-created router. | `string` | `null` | no |
| rules | List of rules associated with this NAT. | <pre>list(object({<br>    description = optional(string),<br>    match       = string<br>    source_ips  = list(string)<br>  }))</pre> | `[]` | no |
| subnetworks | Subnetworks to NAT, only used when config\_source\_subnets equals LIST\_OF\_SUBNETWORKS. | <pre>list(object({<br>    self_link            = string,<br>    config_source_ranges = list(string)<br>    secondary_ranges     = list(string)<br>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | Fully qualified NAT (router) id. |
| name | Name of the Cloud NAT. |
| nat\_ip\_allocate\_option | NAT IP allocation mode. |
| region | Cloud NAT region. |
| router | Cloud NAT router resources (if auto created). |
| router\_name | Cloud NAT router name. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
