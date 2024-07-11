/**
 * Main resources for Cloud Build.
 *
 * Copyright 2023 Translucent Computing Inc.
 */
locals {

  kubert_cluster_name   = "tc-tekstack-kps-prod-cluster"
  kubert_cluster_region = "northamerica-northeast2"
  kubert_cluster_zone   = "northamerica-northeast2-a"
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
      "roles/container.admin",
      "roles/compute.networkAdmin",
      "roles/iap.tunnelResourceAccessor",
      "roles/compute.osLogin",
      "roles/container.clusterAdmin",
      "roles/secretmanager.secretAccessor",
      "roles/cloudsql.admin",
      "roles/storage.admin"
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


resource "google_compute_global_address" "worker_range" {
  name          = var.wp_range_name
  purpose       = var.purpose
  address_type  = var.address_type
  prefix_length = var.allocation_prefix_length
  network       = data.terraform_remote_state.vpc.outputs.vpc_name
  address       = var.alloc_range_address
}

resource "google_service_networking_connection" "worker_pool_conn" {
  provider                = google-beta
  network                 = data.terraform_remote_state.vpc.outputs.vpc_name
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = var.reserved_peering_ranges
}

resource "google_compute_network_peering_routes_config" "peering_routes" {
  project = var.project_id
  peering = google_service_networking_connection.worker_pool_conn.peering
  network = data.terraform_remote_state.vpc.outputs.vpc_name

  import_custom_routes = var.peering_import_custom_routes
  export_custom_routes = var.peering_export_custom_routes
}

# Create private worker pool
resource "google_cloudbuild_worker_pool" "pool" {
  name = var.wp_name
  location = local.kubert_cluster_region
  worker_config {
    disk_size_gb = var.wp_disk_size
    machine_type = var.wp_machine_type
    no_external_ip = false
  }
  network_config {
    peered_network = data.terraform_remote_state.vpc.outputs.vpc_id
    peered_network_ip_range = "${var.alloc_range_address}/${var.cb_prefix_length}"
  }
  depends_on = [google_service_networking_connection.worker_pool_conn]
}

module "firewall" {
  source     = "../../../modules/net_vpc_firewall"
  project_id = var.project_id
  network    = data.terraform_remote_state.vpc.outputs.vpc_name
  default_rules_config = {
    disabled = true
  }
  ingress_rules = {
    allow-cloud-build-to-bastion = {
      description = "Allow Cloud Build Worker Pool to access Bastion Host."
      targets     = ["bastion-host", "ssh"]
      rules       = [{ protocol = "tcp", ports = [22] }]
      source_ranges = ["${var.alloc_range_address}/${var.cb_prefix_length}"]
    }
  }
}
