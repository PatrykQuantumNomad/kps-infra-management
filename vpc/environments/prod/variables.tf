/**
 * Variables for VPC
 *
 * Copyright 2023 Translucent Computing Inc.
 */

variable "project_id" {
  description = "Google Cloud project ID to use."
  type        = string
}

variable "region" {
  description = "The primary region for a subnet."
  type        = string
}


variable "region_secondary" {
  description = "The secondary region for a subnet."
  type        = string
}

variable "short_region" {
  description = "The short name version of the primary region."
  type        = string
}

variable "short_region_secondary" {
  description = "The short name version of the secondary region."
  type        = string
}


variable "group" {
  description = "User group that has access to workstation cluster and config."
  type        = string
}


variable "region_range" {
  description = "CDIR range for the primary region subnet"
  type        = string
}

variable "region_secondary_range" {
  description = "CDIR range for the secondary region subnet"
  type        = string
}
