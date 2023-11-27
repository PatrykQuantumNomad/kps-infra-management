# --------------------------------------------------------------------------------------------------
# Include configurations that are common used across multiple environments.
# --------------------------------------------------------------------------------------------------

# Include the root `terragrunt.hcl` configuration. The root configuration contains settings that are
# common across all components and environments, such as how to configure remote state.
include "root" {
  path = find_in_parent_folders()
}

# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
    source = "../../module"
}

# --------------------------------------------------------------------------------------------------
# Override parameters for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  apps_to_docker_build = [
    {
      app_name   = "atlantis-custom"
      branch     = "refs/heads/master"
      dockerfile = "./Dockerfile"
      registry   = "gcr.io/tcinc-dev/kps/"
      repository = "bitbucket_tcinc_kps-deployment"
    },
    {
      # to-do: this one must be moved to kps-basic-package repository once we have Atlantis up and running.
      app_name   = "developer-tools"
      branch     = "refs/heads/master"
      dockerfile = "./Dockerfile"
      registry   = "gcr.io/tcinc-dev/kps/"
      repository = "bitbucket_tcinc_iac-developer-tools"
    }
  ]
  region = run_cmd("--terragrunt-quiet", "./${get_path_to_repo_root()}/scripts/env.sh", "REGION", "${get_path_to_repo_root()}/.env")
}