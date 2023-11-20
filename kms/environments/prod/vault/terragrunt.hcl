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
