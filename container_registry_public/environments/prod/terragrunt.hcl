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
  name        = "kubert-images"
  description = "Public Kubert Docker image repository."
  format = { docker = { standard = {} } }
  iam = {
    "roles/artifactregistry.reader" = ["allUsers"]
    "roles/artifactregistry.admin" = ["group:devops-crew@translucentcomputing.com"]
  }
  cleanup_policy_dry_run = false
  cleanup_policies = {
    keep-5-versions = {
      action = "KEEP"
      most_recent_versions = {
        keep_count            = 5
      }
    }
    keep-tagged-release = {
      action = "KEEP"
      condition = {
        tag_state             = "TAGGED"
        tag_prefixes          = ["release"]
      }
    }
  }
}
