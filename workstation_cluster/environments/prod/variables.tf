/**
 * Variables for Workstation Cluster
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "project_id" {
  description = "Google Cloud project ID to use."
  type        = string
}

variable "region" {
  description = "The region where to deploy the workstation cluster/"
  type        = string
}

variable "short_region" {
  description = "The short name version of the region where to deploy the workstation cluster/"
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

variable "workstation_cluster_id" {
  description = "Workstation cluster ID."
  type        = string
}

variable "group" {
  description = "User group that has access to workstation cluster and config."
  type        = string
}

variable "workstations" {
  description = "User workstations"
  type = map(object({
      annotations  = optional(map(string))
      display_name = optional(string)
      env          = optional(map(string))
      iam          = optional(map(list(string)), {})
      iam_bindings = optional(map(object({
        role    = string
        members = list(string)
      })), {})
      iam_bindings_additive = optional(map(object({
        role   = string
        member = string
      })), {})
      labels = optional(map(string))
    }))
}
