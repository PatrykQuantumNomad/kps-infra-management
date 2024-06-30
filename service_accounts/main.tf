/**
 * Resources to create service account from the services_account.yaml.
 * The servie accounts create will be allowed to be impersonate by
 * the DevOps group.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Configure providers to be used with ADC
provider "google" {
  user_project_override = true
  billing_project       = var.project_id
}

provider "google-beta" {
  user_project_override = true
  billing_project       = var.project_id
}

locals {
  # load yaml file
  service_accounts_yaml = file("${path.module}/service_accounts.yaml")
  service_accounts      = yamldecode(local.service_accounts_yaml)["serviceAccounts"]

  # Flatten list for roles
  sa_roles_flattened    = flatten([
    for sa in local.service_accounts : [
      for role in sa["roles"] : {
        account_id   = sa["account_id"]
        display_name = sa["display_name"]
        description  = sa["description"]
        disabled     = sa["disabled"]
        role         = role
      }
    ]
  ])
}

# Create service accounts for each entry in the YAML file.
resource "google_service_account" "sa_list" {
  project      = var.project_id
  for_each     = local.service_accounts
  account_id   = each.value["account_id"]
  display_name = each.value["display_name"]
  description  = each.value["description"]
  disabled     = each.value["disabled"]
}

# Updates the IAM policy to grant project role to the service accounts.
resource "google_project_iam_member" "project_roles" {
  for_each   = {for idx, sa in local.sa_roles_flattened : "${sa["account_id"]}_${sa["role"]}" => sa}
  project    = var.project_id
  role       = each.value["role"]
  member     = "serviceAccount:${each.value["account_id"]}@${var.project_id}.iam.gserviceaccount.com"
  depends_on = [google_service_account.sa_list]
}

# Allowe group members to impersonate the service account.
resource "google_service_account_iam_binding" "impersonate_privileged" {
  for_each           = local.service_accounts
  service_account_id = "projects/${var.project_id}/serviceAccounts/${each.value["account_id"]}@${var.project_id}.iam.gserviceaccount.com"
  role               = "roles/iam.serviceAccountTokenCreator"
  members            = [
    "group:${var.group_key}"
  ]
  depends_on         = [google_service_account.sa_list]
}

######## Enable APIs

resource "google_project_service" "compute" {
  project            = var.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "serviceusage" {
  project            = var.project_id
  service            = "serviceusage.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "cloudresourcemanager" {
  project            = var.project_id
  service            = "cloudresourcemanager.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "service_networking_api" {
  project    = var.project_id
  service = "servicenetworking.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "cloud_build_api" {
  project    = var.project_id
  service = "cloudbuild.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "iam_api" {
  project    = var.project_id
  service = "iam.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "iap_api" {
  project    = var.project_id
  service = "iap.googleapis.com"
  disable_on_destroy = false
}
