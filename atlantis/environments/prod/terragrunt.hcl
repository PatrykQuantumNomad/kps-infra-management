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

  service_account  = local.environment_vars.locals.service_account

  group_devops     = local.environment_vars.locals.group_devops

  # Get the path of the startup script
  startup_script_path = "${get_terragrunt_dir()}/../../scripts/startup.sh"

  # Get the path to instance script
  instance_script_path = "${get_terragrunt_dir()}/../../scripts/get_instance_details.sh"

  # This will get the directory name 'prod'
  environment = basename(path_relative_to_include())
}

# Inputs for modules
inputs = {
  environment         = local.environment
  project_id          = local.project_id
  region              = local.region
  short_region        = local.short_region
  zone                = local.zone1
  group               = local.group_devops
  impersonate_account = local.service_account

  enforce_security_policy = true

  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/${local.environment}"

  compute_instance_service_account = "tc-tekstack-kps-${local.environment}-atlts-sa"
  service_account_roles = [
      "roles/compute.admin",
      "roles/iam.serviceAccountUser",
      "roles/iam.serviceAccountAdmin",
      "roles/resourcemanager.projectIamAdmin",
      "roles/storage.admin"
    ]

  startup_script_path = local.startup_script_path
  instance_script_path = local.instance_script_path
  working_path         = get_working_dir()

  boot_disk_name = "tc-tekstack-kps-${local.environment}-atlantis-boot-disk"
  boot_disk_size = 20
  disk_name      = "tc-tekstack-kps-${local.environment}-atlantis-data-disk"
  disk_size      = 200

  data_disk_backup_policy_day  = "SATURDAY"
  data_disk_backup_policy_time = "01:00"
  data_disk_backup_policy_retention_max_days = 20

  template_machine_type    = "n2-standard-4"
  instance_template_image  = "debian-12"
  template_name            = "tc-tekstack-kps-${local.environment}-atlantis"
  instance_group_name      = "tc-tekstack-kps-${local.environment}-atlantis-mig"
  instance_group_port_name = "http"

  glb_hc_interval             = 30
  glb_hc_timeout              = 10
  glb_hc_unhealthy_threshold  = 10
  glb_hc_healthy_threshold    = 1

  glb_security_policy_name    = "tc-tekstack-kps-${local.environment}-security-policy"
}
