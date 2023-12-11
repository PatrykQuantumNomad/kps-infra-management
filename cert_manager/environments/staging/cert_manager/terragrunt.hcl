# --------------------------------------------------------------------------------------------------
# Include configurations that are common used across multiple environments.
# --------------------------------------------------------------------------------------------------

# Include the root `terragrunt.hcl` configuration. The root configuration contains settings that are
# common across all components and environments, such as how to configure remote state.
include "root" {
  path = find_in_parent_folders()
}

# Include the `cert_manager_values.hcl` configuration. This configuration contains settings that are
# common across all components and environments, such as values from release and its inputs.
include "cert_manager_values" {
  path = "${get_terragrunt_dir()}/_common_config/cert_manager_values.hcl"
}

# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
  # Note: the double slash (//) here too is intentional and required. Terragrunt downloads all the code
  # in the folder before the double-slash into the temporary folder so that relative paths between
  # modules work correctly.
  # https://terragrunt.gruntwork.io/docs/features/keep-your-terraform-code-dry/#working-locally
  source = "${get_terragrunt_dir()}/../modules//cert_manager"
}

# --------------------------------------------------------------------------------------------------
# Override parameters for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  cluster_issuer_name             = "letsencrypt-staging"
  acme_url_server                 = "https://acme-staging-v02.api.letsencrypt.org/directory"
  self_signed_cluster_issuer_name = "self-signed-cluster-issuer-staging"
}
