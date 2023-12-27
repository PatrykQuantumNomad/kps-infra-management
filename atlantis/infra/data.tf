/**
 * Data resources for Atlantis Compute VM deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Retrieve VPC from TF state
data "terraform_remote_state" "vpc" {
  backend = "gcs"
  config = {
    bucket = var.data_vpc_bucket
    prefix = var.data_vpc_bucket_prefix
  }
}

# Retrieve netblock IP ranges
data "google_netblock_ip_ranges" "this" {
  for_each = toset([
    "health-checkers",
    "legacy-health-checkers",
    "iap-forwarders"
  ])
  range_type = each.key
}

# Get project details
data "google_project" "project" {}

# Retrieve access token
data "google_service_account_access_token" "default" {
  depends_on = [module.mig]
  target_service_account = var.impersonate_account
  scopes                 = ["cloud-platform"]
  lifetime               = "300s"
}
