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

variable "ingress_ip_name" {
  type        = string
  description = "Field that carries the ingress IP reserved."
}

variable "egress_ip_name" {
  type        = string
  description = "Field that carries the egress IP reserverd."
}

variable "atlantis_domain" {
  type        = string
  description = "Field that carries a domains that must be created as A records within a GCP dns zone."
}

variable "atlantis_zone" {
  type        = string
  description = "Field that carries the DNS Zone where the A redords is going to be created."
}

variable "environment" {
  description = "The deployment environment."
  type        = string
}

variable "vpc_name" {
  description = "VPC name"
  type        = string
}
