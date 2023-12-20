/**
 * Main resources for Atlantis Compute VM deployment.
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

# Get disk image reference
data "google_compute_image" "debian" {
  family  = var.instance_template_image
  project = "debian-cloud"
}

resource "random_string" "suffix" {
  length  = 5
  special = false
}

locals {
  firewall_rules = data.terraform_remote_state.vpc.outputs.firewall_default_rules
  filename       = "${var.working_path}/instance_details_${random_string.suffix.result}.json"
}

# Create service account for Atlantic Compute VM
module "compute_sa" {
  source     = "../../../../../../modules/iam_service_account"
  project_id = var.project_id
  name       = var.compute_instance_service_account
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

# Create instance template for Atlantic Compute VM
module "instance_template" {
  source        = "../../../../../../modules/compute_vm"
  project_id    = var.project_id
  zone          = var.zone
  name          = var.template_name
  description   = "Atlantis Terraform CI/CD VM."
  labels        =  {
    environment = var.environment,
    project     = "kps"
  }

  # Create an instance template
  create_template = true

  instance_type = var.template_machine_type

  network_interfaces = [{
    network    = data.terraform_remote_state.vpc.outputs.vpc_id
    subnetwork = data.terraform_remote_state.vpc.outputs.vpc_subnet_ids["${var.region}/tc-tekstack-kps-${var.short_region}-${var.environment}-subnet"]
  }]

  service_account = {
    email = module.compute_sa.email
  }

  metadata = {
    enable-oslogin = "TRUE"
    startup-script = templatefile(var.startup_script_path, { disk_name_tf_var = var.disk_name })
  }

  # Define firewall tags
  tags = [
    tolist(local.firewall_rules["http"][0]["target_tags"])[0],
    tolist(local.firewall_rules["ssh"][0]["target_tags"])[0]
  ]

  # Define instance scheduling
  instance_schedule = {
    create_config = {
      vm_start = "30 6 * * *"
      vm_stop  = "0 21 * * *"
      timezone = "Canada/Eastern"
    }
  }

  # Define boot disk
  boot_disk = {
    auto_delete = true
    device_name = var.boot_disk_name
    initialize_params = {
      image     = data.google_compute_image.debian.self_link
      size      = var.boot_disk_size
      type      = "pd-standard"
    }
  }

  # Define snapshot schedule for attached disk
  snapshot_schedules = {
    attached-disk = {
      schedule = {
        weekly = [{
          day = var.data_disk_backup_policy_day
          start_time   = var.data_disk_backup_policy_time
        }]
      }
      retention_policy = {
        max_retention_days = var.data_disk_backup_policy_retention_max_days
        on_source_disk_delete_keep = true
      }
    }
  }

  # Define attached disk
  attached_disks = [{
    name        = var.disk_name
    size        = var.disk_size # should be null but module requires it.
    source_type = "attach"
    snapshot_schedule = "attached-disk"
    source = google_compute_disk.data_disk.name
    options     = {
      auto_delete = false
    }
  }]

  # Define shielded instance config
  shielded_config = {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
}

module "mig" {
  source               = "../../../../../../modules/compute_mig"
  project_id           = var.project_id
  location             = var.zone
  name                 = var.instance_group_name
  description          = "Atlantis Terraform CI/CD VM MIG."
  instance_template    = module.instance_template.template.self_link
  default_version_name = "primary"
  target_size          = 1
  named_ports = {
    "${var.instance_group_port_name}" = 80
  }
}

module "glb" {
  source     = "../../../../../../modules/net_lb_app_ext"
  name       = "tc-tekstack-kps-https-lb"
  project_id = var.project_id
  use_classic_version = false
  address = data.terraform_remote_state.vpc.outputs.atlantis_ip.id
  backend_service_configs = {
    default = {
      description = "Atlantis VM backend service."
      backends = [
        { backend = module.mig.group_manager.instance_group }
      ]
      enable_cdn                      = false
      connection_draining_timeout_sec = 0
      protocol                        = "HTTP"
      port_name                       = var.instance_group_port_name
      log_sample_rate                 = 1
      session_affinity                = "NONE"
      timeout_sec                     = 180
      security_policy                 = try(google_compute_security_policy.atlantis_policy[0].name, null)
    }
  }
  health_check_configs = {
    default = {
      description         = "Atlantis VM Health check via http."
      check_interval_sec  = var.glb_hc_interval
      timeout_sec         = var.glb_hc_timeout
      unhealthy_threshold = var.glb_hc_unhealthy_threshold
      healthy_threshold   = var.glb_hc_healthy_threshold
      http = {
        port_specification = "USE_NAMED_PORT"
        port_name          = var.instance_group_port_name
        proxy_header       = "NONE"
      }
    }
  }
  protocol = "HTTPS"
  ssl_certificates = {
    managed_configs = {
      default = {
        description = "Atlantis VM SSL certificate."
        domains = [data.terraform_remote_state.vpc.outputs.atlantis_domain]
      }
    }
  }
  urlmap_config = {
    default_service = "default"
    host_rules = [{
      hosts        = [data.terraform_remote_state.vpc.outputs.atlantis_domain]
      path_matcher = "pathmap"
    }]
    path_matchers = {
      pathmap = {
        default_service = "default"
        path_rules = [{
          paths   = ["/*"]
          service = "default"
        }]
      }
    }
  }
}

resource "time_sleep" "wait_after_mig" {
  depends_on = [module.mig]
  create_duration = "30s" # wait a bit after mig creation
}

# Retrieve access token
data "google_service_account_access_token" "default" {
  depends_on = [module.mig]
  target_service_account = var.impersonate_account
  scopes                 = ["cloud-platform"]
  lifetime               = "300s"
}

# query for the instance in the group until it is running
resource "null_resource" "get_instance_details" {

  provisioner "local-exec" {
    command = "${var.instance_script_path} ${var.instance_group_name} ${var.zone} ${var.project_id} ${data.google_service_account_access_token.default.access_token} ${local.filename}"
  }

  triggers = {
    always_run = "${timestamp()}"
  }

  depends_on = [time_sleep.wait_after_mig]
}
