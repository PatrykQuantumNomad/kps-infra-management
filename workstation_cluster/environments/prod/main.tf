/**
 * Main resources for Workstation Clusters.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


# Retrieve artifact registry from TF state
data "terraform_remote_state" "vpc" {
  backend = "gcs"
  config = {
    bucket = var.data_vpc_bucket
    prefix = var.data_vpc_bucket_prefix
  }
}

module "workstation_cluster" {
  source     = "../../../modules/workstation_cluster"
  project_id = var.project_id
  id         = var.workstation_cluster_id
  location   = var.region
  network_config = {
    network    = data.terraform_remote_state.vpc.outputs.vpc_id
    subnetwork = data.terraform_remote_state.vpc.outputs.vpc_subnet_ids["${var.region}/tc-tekstack-kps-${var.short_region}-prod-subnet"]
  }
  workstation_configs = {
    kps-workstation-config = {
      container = {
        image = "us-central1-docker.pkg.dev/cloud-workstations-images/predefined/code-oss:latest"
      }
      workstations = var. workstations
      private_cluster_config = {
        enable_private_endpoint = false
      }
      iam = {
        "roles/viewer" = ["group:${var.group}"]
      }
      iam_bindings = {
        workstations-config-viewer = {
          role    = "roles/viewer"
          members = ["group:${var.group}"]
        }
      }
      iam_bindings_additive = {
        workstations-config-editor = {
          role   = "roles/editor"
          member = "group:${var.group}"
        }
      }
    }
  }
}
