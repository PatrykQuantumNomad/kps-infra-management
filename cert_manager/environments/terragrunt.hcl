#==========================================================================
#
#   Author: Renato Pacheco
#   Date: 2023/12/08
#
#   Description: hcl file to created the provider, backend and versions files
#   based on available env.hcl file in the _common_config folder.
#
#==========================================================================


#==========================================================================
#
#   Usage: Block created to fetch the variables that will be used across
#   all modules and are provided based on env.hcl file available in the
#   _common_config folder.
#
#==========================================================================
locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config("${get_parent_terragrunt_dir()}/_common_config/env.hcl")

  # Unpack variables for easy access
  project_id = local.environment_vars.locals.project_id
  region     = local.environment_vars.locals.region
  zone1      = local.environment_vars.locals.zone1

  service_account = local.environment_vars.locals.service_account
  bucket_name     = local.environment_vars.locals.bucket_name

  terraform_version       = local.environment_vars.locals.terraform_version
  provider_google_version = local.environment_vars.locals.provider_google_version
  provider_helm_version    = local.environment_vars.locals.provider_helm_version
  provider_kubectl_version = local.environment_vars.locals.provider_kubectl_version
}

#==========================================================================
#
#   Usage: Block created to go through each folder within cert-manager/ and
#   create a backend.tf based on the parameters provided.
#
#   Parameters:
#   - if_exists: if overwrite_terragrunt will recreate the block anytime
#     a terragrunt command runs
#   - config.skip_bucket_creation: if true, will not validate if there's
#     a need to create it.
#
#==========================================================================
remote_state {
  backend = "gcs"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    project                     = "${local.project_id}"
    location                    = "${local.region}"
    bucket                      = "${local.bucket_name}"
    prefix                      = "cert_manager/${path_relative_to_include()}"
    skip_bucket_creation        = true
    impersonate_service_account = "${local.service_account}"
  }
}

#==========================================================================
#
#   Usage: Block created to auto-generate the datasource.tf based on the
#   parameters provided.
#
#   Doc: https://terragrunt.gruntwork.io/docs/reference/config-blocks-and-attributes/#generate
#
#   Parameters:
#   if_exists: if skip, will not overwrite existing files
#
#==========================================================================

generate "remote_terraform_state" {
  path = "datasource.tf"

  if_exists = "skip"

  contents = <<EOF
data "terraform_remote_state" "gke" {
  backend = "gcs"

  config = {
    project              = "${local.project_id}"
    location             = "${local.region}"
    bucket               = "${local.bucket_name}"
    prefix               = "gke"
    impersonate_service_account = "${local.service_account}
  }
}
EOF
}

#==========================================================================
#
#   Usage: Block created to auto-generate the provider.tf based on the
#   parameters provided.
#
#   Doc: https://terragrunt.gruntwork.io/docs/reference/config-blocks-and-attributes/#generate
#
#   Parameters:
#   if_exists: if skip, will not overwrite existing files
#
#==========================================================================
generate "provider" {
  path = "provider.tf"

  if_exists = "overwrite_terragrunt"

  contents = <<EOF
# GCP provider
provider "google" {
  project = "${local.project_id}"
  region  = "${local.region}"
  zone    = "${local.zone1}"
  impersonate_service_account = "${local.service_account}"
}

# GCP Beta provider
provider "google-beta" {
  project = "${local.project_id}"
  region  = "${local.region}"
  zone    = "${local.zone1}"
  impersonate_service_account = "${local.service_account}"
}

provider "helm" {
  kubernetes {
    host = # ???
    client_certificate = # ???
    client_key = # ???
    cluster_ca_certificate = base64decode(data.terraform_remote_state_gke.outputs.ca_certificate) # ????
  }
}

provider "kubectl" {
  host = # ???
  client_certificate = # ???
  client_key = # ???
  cluster_ca_certificate = base64decode(data.terraform_remote_state_gke.outputs.ca_certificate) # ????
}
EOF
}

#==========================================================================
#
#   Usage: Block created to auto-generate the versions.tf based on the
#   parameters provided.
#
#   Doc: https://terragrunt.gruntwork.io/docs/reference/config-blocks-and-attributes/#generate
#
#   Parameters:
#   if_exists: if skip, will not overwrite existing files
#
#==========================================================================
generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
    required_version = "${local.terraform_version}"

  required_providers {
    google = {
      version = "${local.provider_google_version}"
    }
    google-beta = {
      version = "${local.provider_google_version}"
    }
    helm = {
      source = "hashicorp/helm"
      version = "${local.provider_helm_version}"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "${local.provider_kubectl_version}"
    }
  }
}
EOF
}