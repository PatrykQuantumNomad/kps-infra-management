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

  # This will get the directory name 'stage'
  environment = basename(path_relative_to_include())
}

# Inputs for modules
inputs = {
  environment             = local.environment
  project_id              = local.project_id
  region                  = local.region
  short_region            = local.short_region
  region_secondary        = local.region_secondary
  short_region_secondary  = local.short_region_secondary
  group                   = local.group_devops

  vpc_name                = "tc-tekstack-kps-${local.environment}-vpc"

  region_range            = "10.150.0.0/27" # 10.150.0.0 - 10.150.0.31
  region_secondary_range  = "10.151.0.0/27" # 10.151.0.0 - 10.151.0.31

  ingress_ip_name         = "tc-tekstack-kps-${local.environment}-atlantis-ip"
  egress_ip_name          = "tc-tekstack-kps-${local.environment}-nat-ip"

  atlantis_zone   = "tekstackapps"
  atlantis_domain = "atlantis-${local.environment}.kps"
}
