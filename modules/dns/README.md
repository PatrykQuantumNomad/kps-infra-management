# Google Cloud DNS Module

This module allows simple management of Google Cloud DNS zones and records. It supports creating public, private, forwarding, peering, service directory and reverse-managed based zones. To create inbound/outbound server policies, please have a look at the [net-vpc](../net-vpc/README.md) module.

For DNSSEC configuration, refer to the [`dns_managed_zone` documentation](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_managed_zone#dnssec_config).

## Examples

### Private Zone

```hcl
module "private-dns" {
  source     = "../modules/dns"
  project_id = "myproject"
  name       = "test-example"
  zone_config = {
    domain = "test.example."
    private = {
      client_networks = [var.vpc.self_link]
    }
  }
  recordsets = {
    "A localhost" = { records = ["127.0.0.1"] }
    "A myhost"    = { ttl = 600, records = ["10.0.0.120"] }
  }
  iam = {
    "roles/dns.admin" = ["group:dns-administrators@myorg.com"]
  }
}
```

### Forwarding Zone

```hcl
module "private-dns" {
  source     = "../modules/dns"
  project_id = "myproject"
  name       = "test-example"
  zone_config = {
    domain = "test.example."
    forwarding = {
      client_networks = [var.vpc.self_link]
      forwarders      = { "10.0.1.1" = null, "1.2.3.4" = "private" }
    }
  }
}
```

### Peering Zone

```hcl
module "private-dns" {
  source     = "../modules/dns"
  project_id = "myproject"
  name       = "test-example"
  zone_config = {
    domain = "."
    peering = {
      client_networks = [var.vpc.self_link]
      peer_network    = var.vpc2.self_link
    }
  }
}
```

### Routing Policies

```hcl
module "private-dns" {
  source     = "../modules/dns"
  project_id = "myproject"
  name       = "test-example"
  zone_config = {
    domain = "test.example."
    private = {
      client_networks = [var.vpc.self_link]
    }
  }
  recordsets = {
    "A regular" = { records = ["10.20.0.1"] }
    "A geo" = {
      geo_routing = [
        { location = "europe-west1", records = ["10.0.0.1"] },
        { location = "europe-west2", records = ["10.0.0.2"] },
        { location = "europe-west3", records = ["10.0.0.3"] }
      ]
    }

    "A wrr" = {
      ttl = 600
      wrr_routing = [
        { weight = 0.6, records = ["10.10.0.1"] },
        { weight = 0.2, records = ["10.10.0.2"] },
        { weight = 0.2, records = ["10.10.0.3"] }
      ]
    }
  }
}
```

### Reverse Lookup Zone

```hcl
module "private-dns" {
  source     = "../modules/dns"
  project_id = "myproject"
  name       = "test-example"
  zone_config = {
    domain = "0.0.10.in-addr.arpa."
    private = {
      client_networks = [var.vpc.self_link]
    }
  }
}
```

### Public Zone

```hcl
module "public-dns" {
  source     = "../modules/dns"
  project_id = "myproject"
  name       = "example"
  zone_config = {
    domain = "example.com."
    public = {}
  }
  recordsets = {
    "A myhost" = { ttl = 300, records = ["127.0.0.1"] }
  }
  iam = {
    "roles/dns.admin" = ["group:dns-administrators@myorg.com"]
  }
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| description | Domain description. | `string` | `"Terraform managed."` | no |
| iam | IAM bindings in {ROLE => [MEMBERS]} format. | `map(list(string))` | `null` | no |
| name | Zone name, must be unique within the project. | `string` | n/a | yes |
| project\_id | Project id for the zone. | `string` | n/a | yes |
| recordsets | Map of DNS recordsets in "type name" => {ttl, [records]} format. | <pre>map(object({<br>    ttl     = optional(number, 300)<br>    records = optional(list(string))<br>    geo_routing = optional(list(object({<br>      location = string<br>      records  = list(string)<br>    })))<br>    wrr_routing = optional(list(object({<br>      weight  = number<br>      records = list(string)<br>    })))<br>  }))</pre> | `{}` | no |
| zone\_config | DNS zone configuration. | <pre>object({<br>    domain = string<br>    forwarding = optional(object({<br>      forwarders      = optional(map(string))<br>      client_networks = list(string)<br>    }))<br>    peering = optional(object({<br>      client_networks = list(string)<br>      peer_network    = string<br>    }))<br>    public = optional(object({<br>      dnssec_config = optional(object({<br>        non_existence = optional(string, "nsec3")<br>        state         = string<br>        key_signing_key = optional(object(<br>          { algorithm = string, key_length = number }),<br>          { algorithm = "rsasha256", key_length = 2048 }<br>        )<br>        zone_signing_key = optional(object(<br>          { algorithm = string, key_length = number }),<br>          { algorithm = "rsasha256", key_length = 1024 }<br>        )<br>      }))<br>      enable_logging = optional(bool, false)<br>    }))<br>    private = optional(object({<br>      client_networks             = list(string)<br>      service_directory_namespace = optional(string)<br>    }))<br>  })</pre> | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| dns\_keys | DNSKEY and DS records of DNSSEC-signed managed zones. |
| domain | The DNS zone domain. |
| id | Fully qualified zone id. |
| name | The DNS zone name. |
| name\_servers | The DNS zone name servers. |
| zone | DNS zone resource. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->