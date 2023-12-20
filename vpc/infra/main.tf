/**
 * Mian resources for VPC
 *
 * Copyright 2023 Translucent Computing Inc.
 */

module "vpc" {
  source     = "../../../../../../modules/net_vpc"
  project_id              = var.project_id
  name                    = "tc-tekstack-kps-${var.environment}-vpc"
  mtu                     = 1460
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  subnets = [
    {
      ip_cidr_range         = var.region_range
      name                  = "tc-tekstack-kps-${var.short_region}-${var.environment}-subnet"
      region                = var.region
      enable_private_access = true
      iam_bindings = {
        subnet-1-iam = {
          members = ["group:${var.group}"]
          role    = "roles/compute.networkUser"
        }
      }
      flow_logs_config = {
        flow_sampling        = 1
        aggregation_interval = "INTERVAL_5_MIN"
        metadata             = "INCLUDE_ALL_METADATA"
      }
    },
    {
      ip_cidr_range         = var.region_secondary_range
      name                  = "tc-tekstack-kps-${var.short_region_secondary}-${var.environment}-subnet"
      region                = var.region_secondary
      enable_private_access = true
      flow_logs_config = {
        flow_sampling        = 1
        aggregation_interval = "INTERVAL_5_MIN"
        metadata             = "INCLUDE_ALL_METADATA"
      }
    }
  ]
}

# Create default firewall rules
module "firewall" {
  source     = "../../../../../../modules/net_vpc_firewall"
  project_id = var.project_id
  network    = module.vpc.name
}

# Create external addresses
module "addresses" {
  source     = "../../../../../../modules/net_address"
  project_id = var.project_id
  global_addresses = {
    "${var.ingress_ip_name}" = {}
  }
  external_addresses = {
    "${var.egress_ip_name}" = { region = var.region }
  }
}

# Create NAT for na-ne2 region
module "nat_na-ne2" {
  source         = "../../../../../../modules/net_cloudnat"
  project_id     = var.project_id
  region         = var.region
  name           = "tc-tekstack-kps-${var.short_region}-${var.environment}-nat"
  router_network = module.vpc.name
  addresses = [
    module.addresses.external_addresses["${var.egress_ip_name}"].self_link,
  ]
  logging_filter = "ERRORS_ONLY"
}

# Manage domains for the tekstackapps domain
module "dns" {
  source     = "../../../../../../modules/dns"
  project_id = var.project_id
  name       = var.atlantis_zone
  recordsets = {
    "A ${var.atlantis_domain}" = {
      records = [module.addresses.global_addresses["${var.ingress_ip_name}"].address],
      ttl = 300,
    }
  }
}
