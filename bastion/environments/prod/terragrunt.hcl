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
  project_id       = local.environment_vars.locals.project_id
  region           = local.environment_vars.locals.region
  short_region     = local.environment_vars.locals.short_region
  zone1            = local.environment_vars.locals.zone1

  group_devops     = local.environment_vars.locals.group_devops

  # This will get the directory name 'prod'
  environment = basename(path_relative_to_include())
}

# Inputs for infra
inputs = {
  environment         = local.environment
  project_id          = local.project_id
  region              = local.region
  short_region        = local.short_region
  zone                = local.zone1

  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/${local.environment}"

  service_account_name = "tc-tekstack-kps-${local.environment}-bst-sa"

  service_account_roles = [
      "roles/logging.logWriter",
      "roles/monitoring.metricWriter",
      "roles/monitoring.viewer",
      "roles/compute.osLogin",
      "roles/cloudsql.admin"
    ]

  members = [
    "group:${local.group_devops}"
  ]

  google_monitoring_enabled = true
  google_logging_enabled    = true

  instance_type    = "e2-micro"

  cloud_build_ssh_key_secret_name = "tc-tekstack-kps-prod-cloud-build-ssh-key-sm"
}
