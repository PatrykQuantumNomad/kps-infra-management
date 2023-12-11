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
  source = "../../../modules//kms"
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
  project_id = local.project_id

  # define the key ring for all the keys
  keyring = {
    name     = "tc-tekstack-${local.short_region}-prod-keyring",
    location =  local.region
  }

  # define keys
  keys = {
    "tc-tekstack-${local.short_region}-gke-encrypt-key" = {
      rotation_period = "7776000s"
    }
    "tc-tekstack-${local.short_region}-gke-vault-key" = {
      rotation_period = "7776000s"
    }
    "tc-tekstack-${local.short_region}-atlantis-vault-key" = {
      rotation_period = "7776000s"
    }
  }
}
