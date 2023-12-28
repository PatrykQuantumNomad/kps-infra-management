/**
 * Variables for Atlantis Compute VM deployment
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "project_id" {
  description = "Google Cloud project ID to use."
  type        = string
}

variable "region" {
  description = "The region where to deploy Atlantis Compute VM"
  type        = string
}

variable "short_region" {
  description = "The short name version of the region where to deploy Atlantis Compute VM"
  type        = string
}

variable "zone" {
  description = "Compute zone."
  type        = string
}

variable "group" {
  description = "User group that has access to workstation cluster and config."
  type        = string
}

variable "data_vpc_bucket" {
  description = "The GCS bucket where the VPC configuration is stored."
  type        = string
}

variable "data_vpc_bucket_prefix" {
  description = "The GCS bucket prefix where the VPC configuration is stored."
  type        = string
}

variable "enforce_security_policy" {
  description = "Enforce security policy."
  type        = bool
  default     = true
}

variable "service_account_roles" {
  type        = list(string)
  description = "Field that carries the list of roles to be mapped to the service account"
}

variable "compute_instance_service_account" {
  type        = string
  description = "Field that carries the name of the service account used within Atlantis compute instance"
}

variable "boot_disk_name" {
  type        = string
  description = "Field that carries the boot disk name"
}

variable "boot_disk_size" {
  type        = number
  description = "Field that carries the boot disk size"
}

variable "disk_name" {
  type        = string
  description = "Field that carries the disk name"
}

variable "disk_size" {
  type        = number
  description = "Field that carries the disk size"
}

variable "data_disk_backup_policy_day" {
  type        = string
  description = "Field that carries the backup day of execution"
}

variable "data_disk_backup_policy_time" {
  type        = string
  description = "Field that carries the backup time of execution"
}

variable "data_disk_backup_policy_retention_max_days" {
  type        = number
  description = "Maximum age of the snapshot that is allowed to be kept."
}

variable "instance_script_path" {
  description = "Path to the instance details script. The script is used to retrieve info about the instance."
  type        = string
}

variable "working_path" {
  description = "The absolute path where Terragrunt runs Terraform commands."
  type        = string
}

variable "template_name" {
  type        = string
  description = "Field that carries the template name prefix"
}

variable "template_machine_type" {
  type        = string
  description = "Field that carries the machine type to be used while creating new instances"
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "glb_hc_interval" {
  type        = number
  description = "Field that carries the healthcheck interval"
}

variable "glb_hc_timeout" {
  type        = number
  description = "Field that carries the healthcheck timeout"
}

variable "glb_hc_unhealthy_threshold" {
  type        = number
  description = "Field that carries the healthcheck unhealthy threshold"
}

variable "glb_hc_healthy_threshold" {
  type        = number
  description = "Field that carries the healthcheck healthy threshold"
}

variable "glb_security_policy_name" {
  type        = string
  description = "Field that carries the Cloud armor policy name"
}

variable "glb_security_policy_name_iap" {
  type        = string
  description = "Field that carries the Cloud armor IAP policy name"
}

variable "instance_group_port_name" {
  type        = string
  description = "Field that carries the instance group port name"
}

variable "instance_group_name" {
  type        = string
  description = "Field that carries the instance group name"
}

variable "impersonate_account" {
  type        = string
  description = "The service account that TF used for Google provider."
}

variable "enable_oslogin" {
  type        = bool
  description = "Enables OS Login service on the VM"
  default     = false
}

variable "google_monitoring_enabled" {
  type        = bool
  description = "Enable Google Cloud Monitoring"
  default     = true
}

variable "google_logging_enabled" {
  type        = bool
  description = "Enable Google Cloud Logging"
  default     = true
}

variable "google_logging_use_fluentbit" {
  type        = bool
  description = "Enable Google Cloud Logging using Fluent Bit"
  default     = false
}

variable "block_project_ssh_keys_enabled" {
  type        = bool
  description = "Blocks the use of project-wide publich SSH keys"
  default     = false
}

variable "iap" {
  type = object({
    app_title          = optional(string, "Atlantis Application")
    oauth2_client_name = optional(string, "Ops Client")
    email              = optional(string)
  })
  description = "Identity-Aware Proxy for Atlantis in the LB."
  default = {}
}

variable "atlantis_image" {
  type        = string
  description = "Atlantis image to use."
}

variable "atlantis_repo_allow_list" {
  type        = list(string)
  description = "Atlantis requires you to specify an allowlist of repositories it will accept webhooks from."
}

variable "atlantis_port" {
  type        = number
  description = "Atlantis server port to bind to."
}

variable "atlantis_data_dir" {
  type        = string
  description = "Atlantis data directory."
}

variable "atlantis_config_path" {
  type        = string
  description = "Path to atlantis repo config file."
}

variable "bitbucket_ip_ranges_ip4" {
  type        = list(string)
  description = "List of IP4 range for BitBucket to used as a whitelist."
}

variable "bitbucket_ip_ranges_ip6" {
  type        = list(string)
  description = "List of IP6 range for BitBucket to used as a whitelist."
}

variable "atlantis_default_tf_version" {
  description = "Default Terraform version to use with Atlantis."
  type        = string
}
