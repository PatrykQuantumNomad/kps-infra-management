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

  # This will get the directory name 'prod'
  environment = basename(path_relative_to_include())
}

inputs = {
  environment           = local.environment
  project_id            = local.project_id
  region                = local.region

  # Artifact registry TF state config
  data_ar_bucket        = local.bucket_name
  data_ar_bucket_prefix = "artifact_registry/container/${local.environment}"

  # Public artifact registry TF state config
  data_ar_public_bucket        = local.bucket_name
  data_ar_public_bucket_prefix = "artifact_registry/container_public/${local.environment}"

  # Ingress TF state config
  data_ingress_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_ingress_bucket_prefix = "gke/ingress/nginx_ingress/prod"

  # Certs TF state config
  data_certs_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_certs_bucket_prefix = "gke/ingress/cert-manager/certs/prod"

  # VPC state config
  data_vpc_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_vpc_bucket_prefix = "vpc/${local.environment}"

  # Helm repo state config
  data_helm_repo_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_helm_repo_bucket_prefix = "artifact_registry/helm/${local.environment}"

  # Prom stack TF state config
  data_prom_stack_bucket          = "tc-tekstack-kps-terraform-state-bucket"
  data_prom_stack_bucket_prefix = "gke/observability/prometheus-stack/${local.environment}"

  # TF state for external secrets management
  data_es_man_bucket = "tc-tekstack-kps-terraform-state-bucket"
  data_es_man_bucket_prefix = "gke/security/external_secrets/management/${local.environment}"

    # TF state for Keycloak management
  data_kc_man_bucket = "tc-tekstack-kps-terraform-state-bucket"
  data_kc_man_bucket_prefix = "gke/security/keycloak/management/${local.environment}/config"

  # TF state for Keycloak
  data_kc_bucket = "tc-tekstack-kps-terraform-state-bucket"
  data_kc_bucket_prefix = "gke/security/keycloak/${local.environment}"

  # TF state for Bastion Host
  data_bastion_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_bastion_bucket_prefix = "bastion/${local.environment}"

  # TF state for SQL Server assistant database
  data_sql_server_assistant_bucket        = "tc-tekstack-kps-terraform-state-bucket"
  data_sql_server_assistant_bucket_prefix = "gke/assistant-support/sql-server/${local.environment}/deploy"

  # Pool config
  wp_name          = "kubert-pool"
  wp_disk_size     = 100
  wp_machine_type  = "e2-standard-8"
  cb_prefix_length = "24" # Peered network IP range

  # Peering config
  peering_import_custom_routes = true
  peering_export_custom_routes = true

  # Address range config
  wp_range_name            = "cloud-build-allocation"
  alloc_range_address      = "10.20.0.0" # Begining of the IP range
  allocation_prefix_length = "23" # IP range

  # Worker pool connection config
  reserved_peering_ranges  = ["cloud-build-allocation"]
}
