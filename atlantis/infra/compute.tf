/**
 * Compute and MIG resources for Atlantis Compute VM deployment.
 *
 * Copyright 2023 Translucent Computing Inc.
 */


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
    google-logging-enabled       = var.google_logging_enabled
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

  stateful_internal_ip = {
    "main_nic" = {
      interface_name = "nic0"
      delete_rule    = "NEVER"
    }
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
