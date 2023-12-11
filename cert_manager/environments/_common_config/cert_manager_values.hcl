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

inputs = {
  release_name    = "cert-manager"
  repository      = "https://charts.jetstack.io"
  chart           = "cert-manager"
  release_version = "1.13.2"
  namespace       = local.namespace
  values          = [local.cert_manager_values]
}