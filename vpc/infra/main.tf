/**
 * Mian resources for VPC
 *
 * Copyright 2023 Translucent Computing Inc.
 */

module "vpc" {
  source     = "../../../../../../modules/net_vpc"
  project_id              = var.project_id
  name                    = var.vpc_name
  mtu                     = 1460
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
  subnets                 = var.subnets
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
    "${var.atlantis_ingress_ip_name}" = {}
  }
  external_addresses = {
    "${var.egress_ip_name}" = { region = var.region }
    "${var.gke_ingress_ip_name}" = { region = var.region }
  }
  internal_addresses = {
    "${var.gke_internal_ingress_ip_name}" =  {
      description = "IP address reserved for GKE internal passthrough load balancer."
      region      = var.region
      subnetwork  = var.primary_subnet_name
      purpose     = "SHARED_LOADBALANCER_VIP"
    }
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
      records = [module.addresses.global_addresses["${var.atlantis_ingress_ip_name}"].address],
      ttl = 300,
    }
  }
}
