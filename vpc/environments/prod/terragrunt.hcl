# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the infra
terraform {
  source = "${get_terragrunt_dir()}/../../infra"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  # Unpack variables for easy access
  project_id             = local.environment_vars.locals.project_id

  region                 = local.environment_vars.locals.region
  short_region           = local.environment_vars.locals.short_region

  region_secondary       = local.environment_vars.locals.region_secondary
  short_region_secondary = local.environment_vars.locals.short_region_secondary

  group_devops           = local.environment_vars.locals.group_devops

  # This will get the directory name 'prod'
  environment = basename(path_relative_to_include())

  primary_subnet_name = "tc-tekstack-kps-${local.short_region}-${local.environment}-subnet"
}

# Inputs for modules
inputs = {
  environment             = local.environment
  project_id              = local.project_id
  region                  = local.region
  short_region            = local.short_region
  region_secondary        = local.region_secondary
  short_region_secondary  = local.short_region_secondary

  # IPs
  atlantis_ingress_ip_name     = "tc-tekstack-kps-${local.environment}-atlantis-ip"
  gke_ingress_ip_name          = "tc-tekstack-kps-${local.environment}-gke-ip"
  gke_internal_ingress_ip_name = "tc-tekstack-kps-${local.environment}-gke-internal-ip"
  egress_ip_name               = "tc-tekstack-kps-${local.environment}-nat-ip"

  # DNS
  atlantis_zone   = "tekstackapps"
  atlantis_domain = "atlantis.kps"

  # VPC
  vpc_name                = "tc-tekstack-kps-${local.environment}-vpc"
  primary_subnet_name     = local.primary_subnet_name
  subnets = [
    {
      name                  = local.primary_subnet_name
      ip_cidr_range         = "10.150.0.0/24" # 10.150.0.0 - 10.150.0.255
      region                = local.region
      description           = "Primary subnet used in the VPC, to deploy most resources."
      flow_logs_config = {
        flow_sampling        = 1
        aggregation_interval = "INTERVAL_5_MIN"
        metadata             = "INCLUDE_ALL_METADATA"
      }
      secondary_ip_ranges = {
        "gke-pods" = "10.12.0.0/21" # CDIR for maxium 2,048 addresses
        "gke-services" = "10.14.0.0/22" # 1024 servies
        "gke-pods-additional" = "10.16.0.0/21" # CDIR for maxium 2,048 addresses
      }
      iam_bindings = {
        "subnet-1-iam" = {
          members = ["group:${local.group_devops}"]
          role    = "roles/compute.networkUser"
        }
      }
    },
    {
      name                  = "tc-tekstack-kps-${local.short_region_secondary}-${local.environment}-subnet"
      ip_cidr_range         = "10.151.0.0/24" # 10.151.0.0 - 10.151.0.255
      region                = local.region
      description           = "Secondary subnet used in the VPC, to deploy most resources."
      flow_logs_config = {
        flow_sampling        = 1
        aggregation_interval = "INTERVAL_5_MIN"
        metadata             = "INCLUDE_ALL_METADATA"
      }
    },

  ]

  private_pool_peering_vpc_name = "cloud-build-peering"
  private_pool_address_range    = "10.18.0.0/23" # Each private pool created will use /24 from this range. /23 is 512 which is 2 pools

  kubert_gke_master_cidr_block = "172.16.0.32/28"
}
