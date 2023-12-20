locals {
  ingress_values = <<EOF
controller:
  hostPort:
    enabled: true
  terminationGracePeriodSeconds: 0
  service:
    type: "NodePort"
  watchIngressWithoutClass: true
  tolerations:
  - effect: "NoSchedule"
    key: "node-role.kubernetes.io/master"
    operator: "Equal"
  - effect: "NoSchedule"
    key: "node-role.kubernetes.io/control-plane"
    operator: "Equal"
  publishService:
    enabled: false
  extraArgs:
    publish-status-address: "localhost"
EOF
}

# --------------------------------------------------------------------------------------------------
# Include configurations that are common used across multiple environments.
# --------------------------------------------------------------------------------------------------

# Include the root `terragrunt.hcl` configuration. The root configuration contains settings that are
# common across all components and environments, such as how to configure remote state.
include "root" {
  path = find_in_parent_folders()
}

# Include the `ingress_values.hcl` configuration. This configuration contains settings that are
# common across all components and environments, such as values from release and its inputs.
include "ingress_values" {
  path = "../../../../environments/_common_config/ingress_values.hcl"
}

# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
  # Note: the double slash (//) here too is intentional and required. Terragrunt downloads all the code
  # in the folder before the double-slash into the temporary folder so that relative paths between
  # modules work correctly.
  # https://terragrunt.gruntwork.io/docs/features/keep-your-terraform-code-dry/#working-locally
  source = "../../../../modules//ingress"
}

# --------------------------------------------------------------------------------------------------
# Override parameters for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  release_name = "ingress-nginx-local"
  values       = [local.ingress_values]
}
