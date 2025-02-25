# TERRAGRUNT CONFIGURATION
#
# Configuration for the prod environment.
#
# Copyright 2024 Translucent Computing Inc.


# Include configurations that are common used across multiple environments.
include "root" {
  path = find_in_parent_folders()
}

# Include the module
terraform {
  source = "../../../modules//artifact_registry"
}

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config("env.hcl")

  # Unpack variables for easy access
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region
}

# Inputs for modules
inputs = {
  project_id  = local.project_id
  location    = local.region
  name        = "tc-tekstack-kps-${local.short_region}-helm"
  description = "KPS Helm repository."
  format = { docker = { standard = {} } }
}
