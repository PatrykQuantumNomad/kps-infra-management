/**
 * Main resource for Bastion Host Compute VM module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

locals {
  bastion_internal_ip_name = "kps-bastion-ip-internal"
}

# Retrieve VPC from TF state
data "terraform_remote_state" "vpc" {
  backend = "gcs"
  config = {
    bucket = var.data_vpc_bucket
    prefix = var.data_vpc_bucket_prefix
  }
}

# Create service account
module "sa" {
  source            = "../../../../../../modules/iam_service_account"
  project_id        = var.project_id
  name              = var.service_account_name
  iam_project_roles = {
    "${var.project_id}" = var.service_account_roles
  }
  iam_bindings = {
    "bastion" = {
      role    = "roles/iam.serviceAccountUser"
      members = var.members
    }
  }
}

# Create internal addresses
module "bastion_address" {
  source     = "../../../../../../modules/net_address"
  project_id = var.project_id
  internal_addresses = {
    "${local.bastion_internal_ip_name}" =  {
      description = "IP address reserved for KPS Bastion Host."
      region      = var.region
      subnetwork  = data.terraform_remote_state.vpc.outputs.vpc_subnet_ids["${var.region}/tc-tekstack-kps-${var.short_region}-${var.environment}-subnet"]
      purpose     = "GCE_ENDPOINT"
    }
  }
}


# Creae bastion host Compute VM
module "bastion" {
  source        = "../../../../../../modules/compute_vm"
  project_id    = var.project_id
  zone          = var.zone
  name          = "kps-${var.short_region}-${var.environment}-bastion"
  description   = "Bastion host used to access internal VM's"
  instance_type = var.instance_type

  labels         =  {
    environment  = var.environment,
    project      = "kps",
  }

  network_interfaces = [{
    network    = data.terraform_remote_state.vpc.outputs.vpc_id
    subnetwork = data.terraform_remote_state.vpc.outputs.vpc_subnet_ids["${var.region}/tc-tekstack-kps-${var.short_region}-${var.environment}-subnet"]
    nat        = false
    addresses  = {
      internal = module.bastion_address.internal_addresses["${local.bastion_internal_ip_name}"].address
    }
  }]

  tags = concat(
    tolist(data.terraform_remote_state.vpc.outputs.firewall_default_rules["ssh"][0]["target_tags"]),
    ["bastion-host"]
  )

  # Define boot disk
  boot_disk = {
    auto_delete = true
    initialize_params = {
      image = "projects/debian-cloud/global/images/family/debian-12"
      size  = 10
      type = "pd-balanced"
    }
  }

  metadata = {
    enable-oslogin = "TRUE"
    google-logging-enabled       = var.google_logging_enabled
    google-monitoring-enabled    = var.google_monitoring_enabled
    serial-port-enable           = false
    startup-script = join("\n", [
      "#! /bin/bash",
      "apt-get update",
      "apt-get install -y bash-completion kubectl dnsutils tinyproxy",
      "grep -qxF 'Allow localhost' /etc/tinyproxy/tinyproxy.conf || echo 'Allow localhost' >> /etc/tinyproxy/tinyproxy.conf",
      "chown -R tinyproxy:tinyproxy /var/log/tinyproxy/",
      "service tinyproxy restart"
    ])
  }

  service_account = {
    email = module.sa.email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  # Define shielded instance config
  shielded_config = {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
}

# Allow IAP to access bastion host
resource "google_iap_tunnel_instance_iam_binding" "enable_iap" {
  project  = var.project_id
  zone     = var.zone
  instance = module.bastion.name
  role     = "roles/iap.tunnelResourceAccessor"
  members  = var.members
}
