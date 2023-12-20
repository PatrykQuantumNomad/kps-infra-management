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

variable "startup_script_path" {
  description = "Path to the startup script"
  type        = string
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

variable "instance_group_port_name" {
  type        = string
  description = "Field that carries the instance group port name"
}

variable "instance_group_name" {
  type        = string
  description = "Field that carries the instance group name"
}

variable "instance_template_image" {
  type        = string
  description = "Field that carries the operational system image"
}

variable "impersonate_account" {
  type        = string
  description = "The service account that TF used for Google provider."
}
