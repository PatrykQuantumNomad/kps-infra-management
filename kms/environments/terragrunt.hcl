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
#   all modules and are provided based on .env file available in the repo
#   root dir.
#
#   Doc: https://terragrunt.gruntwork.io/docs/reference/built-in-functions/#run_cmd
#
#   Parameters:
#   - if_exists: if overwrite_terragrunt will recreate the block anytime
#     a terragrunt command runs
#   - config.skip_bucket_creation: if true, will not validate if there's
#     a need to create it.
#
#==========================================================================
locals {
  project                  = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/kms/scripts/env.sh", "PROJECT_ID", "${get_path_to_repo_root()}/kms/.env")
  region                   = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/kms/scripts/env.sh", "REGION", "${get_path_to_repo_root()}/kms/.env")
  zone                     = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/kms/scripts/env.sh", "ZONE", "${get_path_to_repo_root()}/kms/.env")
  bucket                   = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/kms/scripts/env.sh", "BUCKET_NAME", "${get_path_to_repo_root()}/kms/.env")
  service_account_name     = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/kms/scripts/env.sh", "SA_NAME", "${get_path_to_repo_root()}/kms/.env")
}

#==========================================================================
#
#   Usage: Block created to go through each folder within kms/ and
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
    project              = "${local.project}"
    location             = "${local.region}"
    bucket               = "${local.bucket}"
    prefix               = "kms/${path_relative_to_include()}"
    skip_bucket_creation = true
  }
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

  if_exists = "skip"

  contents = <<EOF
locals {
  project = "${local.project}"
  region  = "${local.region}"
  zone    = "${local.zone}"
  sa_name = "${local.service_account_name}@${local.project}.iam.gserviceaccount.com"
}

# Intermediate provider that will be used to retrieve an access token for the service account
provider "google" {
 alias = "impersonation"
 scopes = [
   "https://www.googleapis.com/auth/cloud-platform",
   "https://www.googleapis.com/auth/userinfo.email",
 ]
}

# Retrieving the access token that will be used to authenticate as the service account
data "google_service_account_access_token" "default" {
 provider               	= google.impersonation
 target_service_account 	= local.sa_name
 scopes                 	= ["userinfo-email", "cloud-platform"]
 lifetime               	= "1200s"
}

# GCP provider
provider "google" {
  project     = local.project
  region      = local.region
  zone        = local.zone
  access_token = data.google_service_account_access_token.default.access_token
  request_timeout = "60s"
}

# GCP Beta provider
provider "google-beta" {
  project     = local.project
  region      = local.region
  zone        = local.zone
  access_token = data.google_service_account_access_token.default.access_token
  request_timeout = "60s"
}

terraform {
  required_version = "~> 1.5.2"

  required_providers {
    google = {
      version = "5.4.0"
    }
    google-beta = {
      version = "5.4.0"
    }
  }
}
EOF
}
