/**
 * Main resources for Atlantis Compute VM deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

# Generate random string for filename
resource "random_string" "suffix" {
  length  = 5
  special = false
}

# Generate random string for network tags
resource "random_string" "random" {
  length  = 6
  special = false
  lower   = true
  upper   = false
}

locals {
  # Retrieve default firewall rules
  firewall_rules = data.terraform_remote_state.vpc.outputs.firewall_default_rules

  # Atlantis network traffic tags
  atlantis_network_traffic_tags = ["atlantis-${random_string.random.result}"]

  # Generate random file name for instance details script
  filename = "${var.working_path}/instance_details_${random_string.suffix.result}.json"

  # Atlantis UID and GID
  atlantis_uid   = 10000

  # Atlantis container ENV vars
  env_vars = {
    ATLANTIS_DATA_DIR           = var.atlantis_data_dir
    ATLANTIS_PORT               = var.atlantis_port
    ATLANTIS_REPO_ALLOWLIST     = join(",", var.atlantis_repo_allow_list)
    ATLANTIS_ATLANTIS_URL       = "https://${data.terraform_remote_state.vpc.outputs.atlantis_domain}"
    SERVICE_ACCOUNT_JSON        = base64decode(module.compute_sa.key.private_key)
    ATLANTIS_UID                = local.atlantis_uid
    ATLANTIS_GID                = local.atlantis_uid
    ATLANTIS_REPO_CONFIG_JSON   = jsonencode(yamldecode(file(var.atlantis_config_path)))
    ATLANTIS_LOG_LEVEL          = "info"
  }

  # Chunk the IP list since there is a limit of 5 sub expression in security policy expression.
  ip4_ranges_groups = chunklist(var.bitbucket_ip_ranges_ip4, 5)
  ip6_ranges_groups = chunklist(var.bitbucket_ip_ranges_ip6, 5)
}

# Create service account for Atlantis Compute VM
module "compute_sa" {
  source            = "../../../../../../modules/iam_service_account"
  project_id        = var.project_id
  name              = var.compute_instance_service_account
  generate_key      = true
  iam_project_roles = {
    "${var.project_id}" = var.service_account_roles
  }
}

// Create disk for data to be used by Atlantis Compute VM template
resource "google_compute_disk" "data_disk" {
  project = var.project_id
  zone    = var.zone
  name    = var.disk_name
  type    = "pd-standard"
  size    = var.disk_size
  labels  =  {
    environment = var.environment,
    project     = "kps"
  }
}

# SA service agent for IAP - This is for new project
resource "google_project_service_identity" "iap_sa" {
  provider = google-beta
  project  = data.google_project.project.project_id
  service  = "iap.googleapis.com"
}

# IAP owned OAuth2 client
resource "google_iap_client" "iap_client" {
  display_name = var.iap.oauth2_client_name
  brand        = "projects/${data.google_project.project.number}/brands/1058729452937"
}

# IAM policy for IAP
resource "google_iap_web_iam_member" "iap_iam" {
  project = data.google_project.project.project_id
  role    = "roles/iap.httpsResourceAccessor"
  member  = "group:${var.iap.group}"
}

# Add a time delay to wait for the MIG to bootstrap
resource "time_sleep" "wait_after_mig" {
  depends_on = [module.mig]
  create_duration = "30s" # wait a bit after mig creation
}

# query for the instance in the group until it is running
resource "null_resource" "get_instance_details" {

  provisioner "local-exec" {
    command = "if [ \"$GET_INSTANCE\" = \"true\" ]; then ${var.instance_script_path} ${var.instance_group_name} ${var.zone} ${var.project_id} ${data.google_service_account_access_token.default.access_token} ${local.filename}; fi"
  }

  triggers = {
    always_run = "${timestamp()}"
  }

  depends_on = [time_sleep.wait_after_mig]
}

# External data source to read the file
data "external" "instance_details" {
  program = ["sh", "${var.read_instance_script_path}", "${local.filename}"]

  # Ensure it runs after the file is created
  depends_on = [null_resource.get_instance_details]
}
