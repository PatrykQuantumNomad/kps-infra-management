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
  environment_vars = read_terragrunt_config("${get_terragrunt_dir()}/env.hcl")

  # Unpack variables for easy access
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region
  bucket_name      = local.environment_vars.locals.bucket_name
}

inputs = {
  project_id            = local.project_id
  region                = local.region
  data_ar_bucket        = local.bucket_name
  data_ar_bucket_prefix = "artifact_registry/container/prod"
}
