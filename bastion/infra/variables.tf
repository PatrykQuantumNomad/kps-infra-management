/**
 * Variables for Bastion host deployment
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "environment" {
  description = "The deployment environment."
  type        = string
}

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

variable "data_vpc_bucket" {
  description = "The GCS bucket where the VPC configuration is stored."
  type        = string
}

variable "data_vpc_bucket_prefix" {
  description = "The GCS bucket prefix where the VPC configuration is stored."
  type        = string
}

variable "instance_type" {
  description = "Instance type."
  type        = string
}

variable "members" {
  type        = list(string)
  description = "List of IAM resources to allow access to the bastion host"
}

variable "service_account_name" {
  type        = string
  description = "Account ID for the service account"
}

variable "service_account_roles" {
  type        = list(string)
  description = "List of IAM roles to assign to the service account."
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

variable "cloud_build_ssh_key_secret_name" {
  type = string
  description = "Secret name of for the SSH key that is to be used with Cloud Build."
}
