# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2023 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config("env.hcl")

  # Unpack variables for easy access
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region

  group_devops     = local.environment_vars.locals.group_devops
}

# Inputs for modules
inputs = {
  project_id      = local.project_id
  region          = local.region
  short_region    = local.short_region

  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/prod"

  workstation_cluster_id = "tc-tekstack-kps-workstation-cluster"
  group                  = local.group_devops

  workstations =  {
    pat-workstation = {
      display_name = "Crazying coding time, stay away!"
      labels = {
        team = "kps-team"
      }
      iam = {
        "roles/workstations.user" = ["user:patryk@translucentcomputing.com"]
      }
    }
  }
}
