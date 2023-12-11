#==========================================================================
#
#   Author: Renato Pacheco
#   Date: 21/11/2023
#
#   Description: hcl file to created the provider and backend files based on
#   available .env file in the repo root dir.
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
  environment_vars = read_terragrunt_config("../../../../environments/_common_config/env.hcl")

  # Unpack variables for easy access
  project_id               = local.environment_vars.locals.project_id
  region                   = local.environment_vars.locals.region
  zone1                    = local.environment_vars.locals.zone1

  service_account          = local.environment_vars.locals.service_account
  bucket_name              = local.environment_vars.locals.bucket_name

  terraform_version        = local.environment_vars.locals.terraform_version
  provider_google_version  = local.environment_vars.locals.provider_google_version
  provider_helm_version  = local.environment_vars.locals.provider_helm_version
  provider_kubectl_version  = local.environment_vars.locals.provider_kubectl_version

  config_path    = local.environment_vars.locals.config_path
  config_context = local.environment_vars.locals.config_context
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
generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  backend "local" {
    path = "terraform_local.tfstate"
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
provider "helm" {
  kubernetes {
    config_path = "${local.config_path}"
    config_context = "${local.config_context}"
  }
}

provider "kubectl" {
  config_path = "${local.config_path}"
  config_context = "${local.config_context}"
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
  path = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents = <<EOF
terraform {
    required_version = "${local.terraform_version}"

  required_providers {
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