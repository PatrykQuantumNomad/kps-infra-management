# Net Address Reservation Module

This module allows reserving Compute Engine external, global, and internal addresses.

## Examples

### External and global addresses

```hcl
module "addresses" {
  source     = "./fabric/modules/net-address"
  project_id = var.project_id
  external_addresses = {
    one = { region = "europe-west1" }
    two = { region = "europe-west2" }
  }
  global_addresses = {
    app-1 = {}
    app-2 = {}
  }
}
```

### Internal addresses

```hcl
module "addresses" {
  source     = "./fabric/modules/net-address"
  project_id = var.project_id
  internal_addresses = {
    ilb-1 = {
      purpose    = "SHARED_LOADBALANCER_VIP"
      region     = var.region
      subnetwork = var.subnet.self_link
    }
    ilb-2 = {
      address    = "10.0.0.2"
      region     = var.region
      subnetwork = var.subnet.self_link
    }
  }
}
```

### IPv6 addresses

You can reserve both external and internal IPv6 addresses.

```hcl
module "addresses" {
  source     = "./fabric/modules/net-address"
  project_id = var.project_id
  external_addresses = {
    nlb = {
      region     = var.region
      subnetwork = var.subnet.self_link
      ipv6 = {
        endpoint_type = "NETLB"
      }
    }
  }
  internal_addresses = {
    ilb = {
      ipv6       = {}
      purpose    = "SHARED_LOADBALANCER_VIP"
      region     = var.region
      subnetwork = var.subnet.self_link
    }
    vm = {
      ipv6       = {}
      region     = var.region
      subnetwork = var.subnet.self_link
    }
  }
}
```

### PSA addresses

```hcl
module "addresses" {
  source     = "./fabric/modules/net-address"
  project_id = var.project_id
  psa_addresses = {
    cloudsql-mysql = {
      address       = "10.10.10.0"
      network       = var.vpc.self_link
      prefix_length = 24
    }
  }
}
```

### PSC addresses

```hcl
module "addresses" {
  source     = "./fabric/modules/net-address"
  project_id = var.project_id
  psc_addresses = {
    one = {
      address = null
      network = var.vpc.self_link
    }
    two = {
      address = "10.0.0.32"
      network = var.vpc.self_link
    }
  }
}
```

# IPSec Interconnect addresses

```hcl
module "addresses" {
  source     = "./fabric/modules/net-address"
  project_id = var.project_id
  ipsec_interconnect_addresses = {
    vpn-gw-range-1 = {
      address       = "10.255.255.0"
      region        = var.region
      network       = var.vpc.self_link
      prefix_length = 29
    }
    vpn-gw-range-2 = {
      address       = "10.255.255.8"
      region        = var.region
      network       = var.vpc.self_link
      prefix_length = 29
    }
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| external\_addresses | Map of external addresses, keyed by name. | <pre>map(object({<br>    region      = string<br>    description = optional(string, "Terraform managed.")<br>    ipv6 = optional(object({<br>      endpoint_type = string<br>    }))<br>    labels = optional(map(string), {})<br>    name   = optional(string)<br>  }))</pre> | `{}` | no |
| global\_addresses | List of global addresses to create. | <pre>map(object({<br>    description = optional(string, "Terraform managed.")<br>    ipv6        = optional(map(string)) # To be left empty for ipv6<br>    name        = optional(string)<br>  }))</pre> | `{}` | no |
| internal\_addresses | Map of internal addresses to create, keyed by name. | <pre>map(object({<br>    region      = string<br>    subnetwork  = string<br>    address     = optional(string)<br>    description = optional(string, "Terraform managed.")<br>    ipv6        = optional(map(string)) # To be left empty for ipv6<br>    labels      = optional(map(string))<br>    name        = optional(string)<br>    purpose     = optional(string)<br>    tier        = optional(string)<br>  }))</pre> | `{}` | no |
| ipsec\_interconnect\_addresses | Map of internal addresses used for HPA VPN over Cloud Interconnect. | <pre>map(object({<br>    region        = string<br>    address       = string<br>    network       = string<br>    description   = optional(string, "Terraform managed.")<br>    name          = optional(string)<br>    prefix_length = number<br>  }))</pre> | `{}` | no |
| project\_id | Project where the addresses will be created. | `string` | n/a | yes |
| psa\_addresses | Map of internal addresses used for Private Service Access. | <pre>map(object({<br>    address       = string<br>    network       = string<br>    prefix_length = number<br>    description   = optional(string, "Terraform managed.")<br>    name          = optional(string)<br><br>  }))</pre> | `{}` | no |
| psc\_addresses | Map of internal addresses used for Private Service Connect. | <pre>map(object({<br>    address     = string<br>    network     = string<br>    description = optional(string, "Terraform managed.")<br>    name        = optional(string)<br>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| external\_addresses | Allocated external addresses. |
| global\_addresses | Allocated global external addresses. |
| internal\_addresses | Allocated internal addresses. |
| ipsec\_interconnect\_addresses | Allocated internal addresses for HA VPN over Cloud Interconnect. |
| psa\_addresses | Allocated internal addresses for PSA endpoints. |
| psc\_addresses | Allocated internal addresses for PSC endpoints. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
