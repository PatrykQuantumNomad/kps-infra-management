# TERRAGRUNT CONFIGURATION
#
# Global configuration for all the environments
#
# Copyright 2023 Translucent Computing Inc.

locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config("${get_terragrunt_dir()}/env.hcl")

  # Unpack variables for easy access
  project_id                = local.environment_vars.locals.project_id
  region                    = local.environment_vars.locals.region
  zone1                     = local.environment_vars.locals.zone1

  bucket_name               = local.environment_vars.locals.bucket_name

  terraform_version         = local.environment_vars.locals.terraform_version
  provider_google_version   = local.environment_vars.locals.provider_google_version
}


# Configure Terragrunt to automatically store tfstate files in an GCS bucket.
remote_state {
  backend = "gcs"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    project                     = "${local.project_id}"
    location                    = "${local.region}"
    bucket                      = "${local.bucket_name}"
    prefix                      = "service_accounts"
    skip_bucket_creation        = true
  }
}

# Generate Terraform and Provider versions
generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = "${local.terraform_version}"

  required_providers {
    google = {
      version = "${local.provider_google_version}"
    }
    google-beta = {
      version = "${local.provider_google_version}"
    }
  }
}
EOF
}

inputs = {
  project_id = local.project_id

  # Google Cloud group
  group_key = "devops-crew@translucentcomputing.com"

  # Group memebers, not managers
  group_members_roles = [
      {
          "member": "matthew@translucentcomputing.com",
          "roles": ["roles/iam.serviceAccountUser","roles/cloudaicompanion.user", "roles/serviceusage.serviceUsageViewer"]
      }
  ]

  # Group managers
  group_managers = []
}
