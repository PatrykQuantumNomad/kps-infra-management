/**
 * Main resources for Cloud Build.
 *
 * Copyright 2023 Translucent Computing Inc.
 */
locals {

  kubert_cluster_name   = "tc-tekstack-kps-prod-cluster"
  kubert_cluster_region = "northamerica-northeast2"
  kubert_cluster_zone   = "northamerica-northeast2-a"

  # Image names
  image_developer_tools         = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/developer-tools"
  image_atlantis_vm             = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/atlantis-vm"
  image_kube_job                = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/kube-job"
  image_vault_pki_exporter      = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/vault-pki-exporter"
  image_popeye                  = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/popeye"
  image_helm_builder            = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/helm-builder"

  image_command_runner          = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/command-runner"
  image_lobechat_command_runner = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/lobechat-plugin-command-runner"
  image_lobechat                = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/lobechat"

  image_keycloak_theme          = "${data.terraform_remote_state.artifact_registry.outputs.image_path}/keycloak-theme"
}

# Create service account for the cloud build triggers
module "cb_sa" {
  source     = "../../../modules/iam_service_account"
  project_id = var.project_id
  name       = "tc-tekstack-kps-cb-sa"
  iam_project_roles = {
    "${var.project_id}" = [
      "roles/cloudbuild.builds.builder",
      "roles/iam.serviceAccountUser",
      "roles/container.developer",
      "roles/cloudbuild.workerPoolUser",
      "roles/container.admin"
    ]
  }
}

# Create cloud build triggers
module "image_triggers" {
  source     = "../../../modules/source_repository"
  project_id = var.project_id
  location   = var.region
  triggers   = local.triggers
}

# Create private worker pool
resource "google_cloudbuild_worker_pool" "pool" {
  name = "kubert-pool"
  location = local.kubert_cluster_region
  worker_config {
    disk_size_gb = 100
    machine_type = "e2-standard-8"
    no_external_ip = false
  }
  network_config {
    peered_network = data.terraform_remote_state.vpc.outputs.private_pool_peering_vpc_id
    peered_network_ip_range = "/29"
  }
}
