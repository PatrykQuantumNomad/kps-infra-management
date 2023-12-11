# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the module
terraform {
  source = "../../../modules//net_vpc"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config("env.hcl")

  # Unpack variables for easy access
  project_id             = local.environment_vars.locals.project_id

  region                 = local.environment_vars.locals.region
  short_region           = local.environment_vars.locals.short_region

  region_secondary       = local.environment_vars.locals.region_secondary
  short_region_secondary = local.environment_vars.locals.short_region_secondary

  group_devops           = local.environment_vars.locals.group_devops
}

# Inputs for modules
inputs = {
  project_id              = local.project_id
  name                    = "tc-tekstack-kps-prod-vpc"
  mtu                     = 1460
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"

  subnets = [
    {
      ip_cidr_range         = "10.150.0.0/24" # 10.150.0.0 - 10.150.0.255
      name                  = "tc-tekstack-kps-${local.short_region}-prod-subnet"
      region                = local.region
      enable_private_access = true
      iam_bindings = {
        subnet-1-iam = {
          members = ["group:${local.group_devops}"]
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
      ip_cidr_range         = "10.151.0.0/24" # 10.151.0.0 - 10.151.0.255
      name                  = "tc-tekstack-kps-${local.short_region_secondary}-prod-subnet"
      region                = local.region_secondary
      enable_private_access = true
      flow_logs_config = {
        flow_sampling        = 1
        aggregation_interval = "INTERVAL_5_MIN"
        metadata             = "INCLUDE_ALL_METADATA"
      }
    }
  ]
}
