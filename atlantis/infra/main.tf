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

# Get project details
data "google_project" "project" {}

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
    ATLANTIS_DATA_DIR         = var.atlantis_data_dir
    ATLANTIS_PORT             = var.atlantis_port
    ATLANTIS_REPO_ALLOWLIST   = join(",", var.atlantis_repo_allow_list)
    ATLANTIS_ATLANTIS_URL     = "https://${data.terraform_remote_state.vpc.outputs.atlantis_domain}"
    SERVICE_ACCOUNT_JSON      = base64decode(module.compute_sa.key.private_key)
    ATLANTIS_UID              = local.atlantis_uid
    ATLANTIS_GID              = local.atlantis_uid
    ATLANTIS_REPO_CONFIG_JSON = jsonencode(yamldecode(file(var.atlantis_config_path)))
  }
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

data "cloudinit_config" "config" {
  gzip          = false
  base64_encode = false

  part {
    filename     = "atlantis-chown-disk.service"
    content_type = "text/cloud-config"
    content = yamlencode({
      write_files = [
        {
          path        = "/etc/systemd/system/atlantis-chown-disk.service"
          permissions = "0644"
          owner       = "root"
          content     = <<EOF
          [Unit]
          Description=Change ownership of the mount path to the Atlantis uid
          Wants=konlet-startup.service
          After=konlet-startup.service
          [Service]
          ExecStart=/bin/chown ${local.atlantis_uid} /mnt/disks/gce-containers-mounts/gce-persistent-disks/${var.disk_name}
          Restart=on-failure
          RestartSec=30
          StandardOutput=journal+console
          [Install]
          WantedBy=multi-user.target
          EOF
        }
      ]
    })
  }

  part {
    filename     = "runcmda"
    content_type = "text/cloud-config"
    merge_type   = "list(append)+dict(no_replace, recurse_list)+str()"
    content = yamlencode({
      runcmd = [
        "systemctl daemon-reload",
        "systemctl start --no-block atlantis-chown-disk.service"
      ]
    })
  }
}

# Create container for Atlantis server.
module "container" {
  source  = "terraform-google-modules/container-vm/google"
  version = "3.1.0"

  container = {
    image = var.atlantis_image
    securityContext = {
      privileged = false
    }
    tty = true

    env = [for key, value in local.env_vars : {
      name  = key
      value = value
    }]

    # Declare volumes to be mounted.
    volumeMounts = [
      {
        mountPath = var.atlantis_data_dir
        name      = var.disk_name
        readOnly  = false
      },
    ]
  }

  # Declare the Volumes which will be used for mounting.
  volumes = [
    {
      name = var.disk_name

      gcePersistentDisk = {
        pdName = var.disk_name
        fsType = "ext4"
      }
    },
  ]

  restart_policy = "Always"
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

module "firewall" {
  source     = "../../../../../../modules/net_vpc_firewall"
  project_id = var.project_id
  network    = data.terraform_remote_state.vpc.outputs.vpc_id
  default_rules_config = {
    disabled = true
  }
  ingress_rules = {
    allow-ingress-helth-checks = {
      description        = "Allow ingress for health checks to Atlantis VM."
      source_ranges      = distinct(concat(
        data.google_netblock_ip_ranges.this["health-checkers"].cidr_blocks_ipv4,
        data.google_netblock_ip_ranges.this["legacy-health-checkers"].cidr_blocks_ipv4,
      ))
      targets = local.atlantis_network_traffic_tags
    }
  }
}


# Create instance template for Atlantic Compute VM
module "instance_template" {
  source         = "../../../../../../modules/compute_vm"
  project_id     = var.project_id
  zone           = var.zone
  name           = var.template_name
  description    = "Atlantis Terraform CI/CD VM."
  labels         =  {
    environment  = var.environment,
    project      = "kps",
    container-vm = module.container.vm_container_label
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
    scopes = ["https://www.googleapis.com/auth/cloud-platform","https://www.googleapis.com/auth/logging.write","https://www.googleapis.com/auth/monitoring","https://www.googleapis.com/auth/devstorage.full_control"]
  }

  metadata = {
    user-data                    = data.cloudinit_config.config.rendered
    gce-container-declaration    = module.container.metadata_value
    google-logging-enabled       = var.google_monitoring_enabled
    google-logging-use-fluentbit = var.google_logging_use_fluentbit
    google-monitoring-enabled    = var.google_monitoring_enabled
    block-project-ssh-keys       = var.block_project_ssh_keys_enabled
    enable-oslogin               = var.enable_oslogin
    serial-port-enable           = false
  }

  # Define firewall tags
  tags = concat(local.atlantis_network_traffic_tags,tolist(local.firewall_rules["ssh"][0]["target_tags"]))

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
      image     = module.container.source_image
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

# Create Compute managed instance group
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
    "${var.instance_group_port_name}" = var.atlantis_port
  }

  stateful_disks = {
    "${var.disk_name}" = false
  }

  update_policy = {
    type                           = "PROACTIVE"
    minimal_action                 = "RESTART"
    most_disruptive_allowed_action = "REPLACE"
    max_surge = {
      fixed = 0
    }
    max_unavailable = {
      fixed = 1
    }
    replacement_method             = "RECREATE"
  }
}

# SA service agent for IAP
# Once created, this resource cannot be updated or destroyed. These actions are a no-op.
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
  member  = "user:${var.iap.email}"
}


# Create Global Load blancer and associted networking assets
module "glb" {
  source     = "../../../../../../modules/net_lb_app_ext"
  name       = "tc-tekstack-kps-${var.environment}-atlantis-lb"
  project_id = var.project_id
  use_classic_version = false
  address = data.terraform_remote_state.vpc.outputs.atlantis_ip.id
  backend_service_configs = {
    default = {
      description = "Atlantis VM backend service."
      backends = [
        {
          backend         = module.mig.group_manager.instance_group
          balancing_mode  =  "UTILIZATION"
          max_utilization = 0.8
        }
      ]
      enable_cdn                      = false
      connection_draining_timeout_sec = 5
      protocol                        = "HTTP"
      port_name                       = var.instance_group_port_name
      log_sample_rate                 = 1
      session_affinity                = "NONE"
      timeout_sec                     = 180
      security_policy                 = try(google_compute_security_policy.atlantis_policy[0].name, null)
    }
    iap = {
      description = "Atlantis VM IAP backend service."
      backends = [
        {
          backend         = module.mig.group_manager.instance_group
          balancing_mode  =  "UTILIZATION"
          max_utilization = 0.8
        }
      ]
      iap_config = try({
        oauth2_client_id     = google_iap_client.iap_client.client_id,
        oauth2_client_secret = google_iap_client.iap_client.secret
      }, null)
      enable_cdn                      = false
      connection_draining_timeout_sec = 5
      protocol                        = "HTTP"
      port_name                       = var.instance_group_port_name
      log_sample_rate                 = 1
      session_affinity                = "NONE"
      timeout_sec                     = 180
      security_policy                 = try(google_compute_security_policy.atlantis_policy_iap[0].name, null)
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
        port         = var.atlantis_port
        request_path = "/healthz"
        proxy_header = "NONE"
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
    default_url_redirect = {
      host          = data.terraform_remote_state.vpc.outputs.atlantis_domain
      https         = true
      response_code = "MOVED_PERMANENTLY_DEFAULT"
      strip_query   = false
    }
    host_rules = [{
      hosts        = [data.terraform_remote_state.vpc.outputs.atlantis_domain]
      path_matcher = "public"
    }]
    path_matchers = {
      public = {
        default_service = "iap"
        path_rules = [{
          paths   = ["/events"]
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
