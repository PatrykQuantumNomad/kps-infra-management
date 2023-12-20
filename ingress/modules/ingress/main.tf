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
