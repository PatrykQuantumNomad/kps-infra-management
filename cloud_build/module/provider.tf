locals {
  project     = "tcinc-dev"
  region      = "northamerica-northeast2"
  zone        = "northamerica-northeast2-a"
  state_bucket_name = "tc-tekstack-kps-terraform-state-bucket"

}

# Intermediate provider that will be used to retrieve an access token for the service account
provider "google" {
 alias = "impersonation"
 scopes = [
   "https://www.googleapis.com/auth/cloud-platform",
   "https://www.googleapis.com/auth/userinfo.email",
 ]
}

# Retrieving the access token that will be used to authenticate as the service account
data "google_service_account_access_token" "default" {
 provider               	= google.impersonation
 target_service_account 	= data.terraform_remote_state.tc_tekstack_cloud_build_sa.outputs.service_account.email
 scopes                 	= ["userinfo-email", "cloud-platform"]
 lifetime               	= "1200s"
}

# GCP provider
provider "google" {
  project     = local.project
  region      = local.region
  zone        = local.zone
  access_token = data.google_service_account_access_token.default.access_token
  request_timeout = "60s"
}

# GCP Beta provider
provider "google-beta" {
  project     = local.project
  region      = local.region
  zone        = local.zone
  access_token = data.google_service_account_access_token.default.access_token
  request_timeout = "60s"
}

terraform {
  required_version = "~> 1.5.2"

  required_providers {
    google = {
      version = "5.4.0"
    }
    google-beta = {
      version = "5.4.0"
    }
  }
}