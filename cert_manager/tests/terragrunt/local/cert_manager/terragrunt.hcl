# --------------------------------------------------------------------------------------------------
# Local variables
# --------------------------------------------------------------------------------------------------

locals {
  namespace           = "cert-manager"
  cert_manager_values = <<EOF
global:
  leaderElection:
    namespace: ${local.namespace}
  podSecurityPolicy:
    enabled: false
    useAppArmor: false
  logLevel: 2
clusterResourceNamespace: ${local.namespace}
installCRDs: true
replicaCount: 1
prometheus:
  enabled: false
podDnsPolicy: "None"
podDnsConfig:
  nameservers:
    - "1.1.1.1"
    - "8.8.8.8"
resources:
  limits:
    cpu: 100m
    memory: 250Mi
  requests:
    cpu: 100m
    memory: 250Mi
webhook:
  replicaCount: 1
  timeoutSeconds: 10
  securePort: 10250
  resources:
    limits:
      cpu: 50m
      memory: 40Mi
    requests:
      cpu: 50m
      memory: 40Mi
cainjector:
  enabled: true
  replicaCount: 1
  resources:
    limits:
      cpu: 100m
      memory: 250Mi
    requests:
      cpu: 100m
      memory: 250Mi
startupapicheck:
  enabled: true
  resources:
    limits:
      cpu: 10m
      memory: 32Mi
    requests:
      cpu: 10m
      memory: 32Mi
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

# --------------------------------------------------------------------------------------------------
# Include the module
# --------------------------------------------------------------------------------------------------
terraform {
  # Note: the double slash (//) here too is intentional and required. Terragrunt downloads all the code
  # in the folder before the double-slash into the temporary folder so that relative paths between
  # modules work correctly.
  # https://terragrunt.gruntwork.io/docs/features/keep-your-terraform-code-dry/#working-locally
  source = "../../../../modules//cert_manager"
}

# --------------------------------------------------------------------------------------------------
# Override parameters for this environment
# --------------------------------------------------------------------------------------------------
inputs = {
  release_name                    = "cert-manager"
  repository                      = "https://charts.jetstack.io"
  chart                           = "cert-manager"
  release_version                 = "1.13.2"
  namespace                       = local.namespace
  values                          = [local.cert_manager_values]
  cluster_issuer_name             = "letsencrypt-staging"
  acme_url_server                 = "https://acme-staging-v02.api.letsencrypt.org/directory"
  self_signed_cluster_issuer_name = "self-signed-cluster-issuer-staging"
}