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
  # Note: the double slash (//) here too is intentional and required. Terragrunt downloads all the code
  # in the folder before the double-slash into the temporary folder so that relative paths between
  # modules work correctly.
  # https://terragrunt.gruntwork.io/docs/features/keep-your-terraform-code-dry/#working-locally
  source = "../../../modules//kms"
}

# --------------------------------------------------------------------------------------------------
# Override parameters for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  keyring_name    = "vault-keyring"
  key_name        = "vault-key"
  rotation_period = "90d"
}
