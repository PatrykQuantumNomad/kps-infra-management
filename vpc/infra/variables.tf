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

variable "atlantis_ingress_ip_name" {
  type        = string
  description = "Field that carries the Atlantis ingress IP reserved."
}

variable "gke_ingress_ip_name" {
  type        = string
  description = "Field that carries the GKE ingress IP reserved."
}

variable "gke_internal_ingress_ip_name" {
  type        = string
  description = "Field that carries the GKE internal ingress IP reserved."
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

variable "primary_subnet_name" {
  description = "Name of the primary subnet to be used for most resource deployments."
  type        = string
}

variable "subnets" {
  description = "Subnet configuration."
  type = list(object({
    name                  = string
    ip_cidr_range         = string
    region                = string
    description           = optional(string)
    enable_private_access = optional(bool, true)
    flow_logs_config = optional(object({
      aggregation_interval = optional(string)
      filter_expression    = optional(string)
      flow_sampling        = optional(number)
      metadata             = optional(string)
      # only if metadata == "CUSTOM_METADATA"
      metadata_fields = optional(list(string))
    }))
    ipv6 = optional(object({
      access_type = optional(string, "INTERNAL")
      # this field is marked for internal use in the API documentation
      # enable_private_access = optional(string)
    }))
    secondary_ip_ranges = optional(map(string))

    iam = optional(map(list(string)), {})
    iam_bindings = optional(map(object({
      role    = string
      members = list(string)
      condition = optional(object({
        expression  = string
        title       = string
        description = optional(string)
      }))
    })), {})
    iam_bindings_additive = optional(map(object({
      member = string
      role   = string
      condition = optional(object({
        expression  = string
        title       = string
        description = optional(string)
      }))
    })), {})
  }))
  default  = []
  nullable = false
}

variable "private_pool_peering_vpc_name" {
  description = "Name of the private pool peering VPC"
  type        = string
}

variable "private_pool_address_range" {
  description = "Cloud build private pool IP range"
  type        = string
}

variable "kubert_gke_master_cidr_block" {
  description = "The IP address range of the GKE cluster control plane. It must have a /28 prefix"
  type        = string
}
