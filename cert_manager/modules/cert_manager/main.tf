/*
    Copyright 2023 Translucent Computing Inc

    Terraform code developed to install tools by Helm.
*/

# Deploy Helm release
resource "helm_release" "this" {
  name       = var.release_name
  repository = var.repository
  chart      = var.chart
  version    = var.release_version
  namespace  = var.namespace
  values     = var.values
  create_namespace = true
}

resource "kubectl_manifest" "lets_encrypt_cluster_issuer" {
  depends_on = [helm_release.this]
  yaml_body  = <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: ${var.cluster_issuer_name}
spec:
  # ACME issuer configuration
  # `email` - the email address to be associated with the ACME account (make sure it's a valid one)
  # `server` - the URL used to access the ACME server's directory endpoint
  # `privateKeySecretRef` - Kubernetes Secret to store the automatically generated ACME account private key
  acme:
    email: devops-crew@translucentcomputing.com
    server: ${var.acme_url_server}
    privateKeySecretRef:
      name: letsencrypt-nginx-private-key
    solvers:
      # Use the HTTP-01 challenge provider
      - http01:
          ingress:
            class: nginx
EOF
}

resource "kubectl_manifest" "self_signed_cluster_issuer" {
  depends_on = [helm_release.this]
  yaml_body = <<EOF
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: ${var.self_signed_cluster_issuer_name}
spec:
  selfSigned: {}
EOF
}