#==========================================================================
#
#   Author: Atila R Santos
#   Date: 11/01/2023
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
  project                  = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/scripts/env.sh", "PROJECT_ID", "${get_path_to_repo_root()}/.env")
  region                   = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/scripts/env.sh", "REGION", "${get_path_to_repo_root()}/.env")
  zone                     = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/scripts/env.sh", "ZONE", "${get_path_to_repo_root()}/.env")
  state_bucket_name        = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/scripts/env.sh", "BUCKET_NAME", "${get_path_to_repo_root()}/.env")
}

#==========================================================================
#
#   Usage: Block created to go through each folder within atlantis/ and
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
    bucket               = "${local.state_bucket_name}"
    prefix               = "kps-infra-management/cloud-build/${path_relative_to_include()}"
    skip_bucket_creation = true
  }
}
