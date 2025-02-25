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

  # Get the path to instance script
  instance_script_path = "${get_terragrunt_dir()}/../../scripts/get_instance_details.sh"
  read_instance_script_path = "${get_terragrunt_dir()}/../../scripts/read_instance_details_file.sh"

  # This will get the directory name 'prod'
  environment = basename(path_relative_to_include())

  # Get Atlantis config file
  atlantis_config_path = find_in_parent_folders("server_atlantis.yaml")

  # Get BitBucket IPs file
  bitbucket_ip_ranges_file_ip4 = find_in_parent_folders("bitbucket_ips_ip4.txt")
  bitbucket_ip_ranges_file_ip6 = find_in_parent_folders("bitbucket_ips_ip6.txt")
}

# Inputs for infra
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
      "roles/storage.admin",
      "roles/compute.admin",
      "roles/compute.serviceAgent",
      "roles/iam.serviceAccountUser",
      "roles/iam.serviceAccountAdmin",
      "roles/iam.serviceAccountTokenCreator",
      "roles/iam.serviceAccountDeleter",
      "roles/resourcemanager.projectIamAdmin",
      "roles/secretmanager.secretAccessor",
      "roles/logging.logWriter",
      "roles/monitoring.metricWriter",
      "roles/artifactregistry.reader",
      "roles/container.serviceAgent"
    ]

  instance_script_path = local.instance_script_path
  read_instance_script_path = local.read_instance_script_path
  working_path         = get_working_dir()

  atlantis_image           = "northamerica-northeast2-docker.pkg.dev/tcinc-dev/tc-tekstack-kps-na-ne2-docker-images/atlantis-vm:5096ca9"
  atlantis_repo_allow_list = [
    "bitbucket.org/tcinc/kps-cluster-deployment",
    "bitbucket.org/tcinc/kps-basic-package",
    "bitbucket.org/tcinc/kps-infra-management",
    "bitbucket.org/tcinc/kps-observability-package",
    "bitbucket.org/tcinc/kps-assistant",
    "bitbucket.org/tcinc/kps-assistant-support",
    "bitbucket.org/tcinc/kps-langflow",
  ]
  atlantis_port               = 5000
  atlantis_data_dir           = "/home/atlantis"
  atlantis_config_path        = local.atlantis_config_path
  bitbucket_ip_ranges_ip4     =  split("\n", trimspace(file(local.bitbucket_ip_ranges_file_ip4)))
  bitbucket_ip_ranges_ip6     =  split("\n", trimspace(file(local.bitbucket_ip_ranges_file_ip6)))

  boot_disk_name = "tc-tekstack-kps-${local.environment}-atlantis-boot-disk"
  boot_disk_size = 20
  disk_name      = "tc-tekstack-kps-${local.environment}-atlantis-data-disk"
  disk_size      = 50

  data_disk_backup_policy_day  = "SATURDAY"
  data_disk_backup_policy_time = "01:00"
  data_disk_backup_policy_retention_max_days = 2

  google_monitoring_enabled      = true
  google_logging_use_fluentbit   = true
  google_logging_enabled         = true
  block_project_ssh_keys_enabled = false
  enable_oslogin                 = true

  template_machine_type    = "e2-standard-2"
  template_name            = "tc-tekstack-kps-${local.environment}-atlantis"
  instance_group_name      = "tc-tekstack-kps-${local.environment}-atlantis-mig"
  instance_group_port_name = "atlantis"

  glb_hc_interval             = 30
  glb_hc_timeout              = 10
  glb_hc_unhealthy_threshold  = 10
  glb_hc_healthy_threshold    = 1

  glb_security_policy_name     = "tc-tekstack-kps-${local.environment}-security-policy"
  glb_security_policy_name_iap = "tc-tekstack-kps-${local.environment}-iap-security-policy"

  iap = {
    app_title          = "Atlantis CI/C Application"
    oauth2_client_name = "Atlantis Ops Client"
    group              = "devops-crew@translucentcomputing.com"
  }
}
