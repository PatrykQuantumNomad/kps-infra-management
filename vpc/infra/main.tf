/**
 * Main resources for VPC
 * This configuration sets up the main resources required for a Virtual Private Cloud (VPC)
 * in a GCP project. It includes creating the VPC, firewall rules, external and internal
 * addresses, NAT gateway, and DNS records.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Module to create a Virtual Private Cloud (VPC) for GKE and related resources
module "vpc" {
  source     = "../../../../../../modules/net_vpc"
  project_id              = var.project_id  # GCP project ID
  name                    = var.vpc_name    # Name of the VPC
  mtu                     = 1460            # Maximum Transmission Unit size
  auto_create_subnetworks = false           # Disable auto-creation of subnets
  routing_mode            = "REGIONAL"      # Set routing mode to regional
  subnets                 = var.subnets     # List of subnets to be created in the VPC
}

# Module to create default firewall rules for the VPC
module "firewall" {
  source     = "../../../../../../modules/net_vpc_firewall"
  project_id = var.project_id       # GCP project ID
  network    = module.vpc.name      # Reference to the VPC network name
}

# Module to create external and internal IP addresses
module "addresses" {
  depends_on = [ module.vpc ]
  source     = "../../../../../../modules/net_address"
  project_id = var.project_id       # GCP project ID

  # Map of global IP addresses
  global_addresses = {
    "${var.atlantis_ingress_ip_name}" = {}
  }

  # Map of external IP addresses with their respective regions
  external_addresses = {
    "${var.egress_ip_name}" = { region = var.region }
    "${var.gke_ingress_ip_name}" = { region = var.region }
  }

  # Map of internal IP addresses with details
  internal_addresses = {
    "${var.gke_internal_ingress_ip_name}" =  {
      description = "IP address reserved for GKE internal passthrough load balancer."
      region      = var.region             # Region for the internal IP address
      subnetwork  = var.primary_subnet_name # Subnetwork for the internal IP address
      purpose     = "SHARED_LOADBALANCER_VIP" # Purpose of the IP address
    }
  }
}

# Module to create a NAT gateway for the specified region
module "nat_na-ne2" {
  source         = "../../../../../../modules/net_cloudnat"
  project_id     = var.project_id   # GCP project ID
  region         = var.region       # Region for the NAT gateway
  name           = "tc-tekstack-kps-${var.short_region}-${var.environment}-nat" # Name of the NAT gateway
  router_network = module.vpc.name  # Reference to the VPC network name

  # List of external addresses used by the NAT
  addresses = [
    module.addresses.external_addresses["${var.egress_ip_name}"].self_link,
  ]

  logging_filter = "ERRORS_ONLY"    # Logging option for the NAT gateway
}

# Module to manage DNS records for the specified domain
module "dns" {
  source     = "../../../../../../modules/dns"
  project_id = var.project_id       # GCP project ID
  name       = var.atlantis_zone    # DNS zone name

  # Map of DNS record sets with details
  recordsets = {
    "A ${var.atlantis_domain}" = {
      records = [module.addresses.global_addresses["${var.atlantis_ingress_ip_name}"].address],
      ttl = 300,                    # Time to Live for the DNS record
    }
  }
}

# Module to create the new VPC network for private pool peering
module "private_pool_peering_vpc" {
  source     = "../../../../../../modules/net_vpc"
  project_id = var.project_id                  # GCP project ID
  name       = var.private_pool_peering_vpc_name # Name of the new VPC
  mtu        = 1460                            # Maximum Transmission Unit size
  auto_create_subnetworks = false              # Disable auto-creation of subnets
  routing_mode = "REGIONAL"                    # Set routing mode to regional
  subnets = []
  psa_configs = [{
    ranges = {
      "cloud-build" = var.private_pool_address_range
    }
    export_routes = true
  }]
}
