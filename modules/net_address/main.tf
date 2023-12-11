/**
 * Resources for Net Address module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

resource "google_compute_global_address" "global" {
  for_each    = var.global_addresses
  project     = var.project_id
  name        = coalesce(each.value.name, each.key)
  description = each.value.description
  ip_version  = each.value.ipv6 != null ? "IPV6" : "IPV4"
}

resource "google_compute_address" "external" {
  provider           = google-beta
  for_each           = var.external_addresses
  project            = var.project_id
  name               = coalesce(each.value.name, each.key)
  description        = each.value.description
  address_type       = "EXTERNAL"
  ip_version         = each.value.ipv6 != null ? "IPV6" : "IPV4"
  ipv6_endpoint_type = try(each.value.ipv6.endpoint_type, null)
  region             = each.value.region
  labels             = each.value.labels
}

resource "google_compute_address" "internal" {
  provider     = google-beta
  for_each     = var.internal_addresses
  project      = var.project_id
  name         = coalesce(each.value.name, each.key)
  description  = each.value.description
  address_type = "INTERNAL"
  region       = each.value.region
  subnetwork   = each.value.subnetwork
  address      = each.value.address
  ip_version   = each.value.ipv6 != null ? "IPV6" : "IPV4"
  network_tier = each.value.tier
  purpose      = each.value.purpose
  labels       = coalesce(each.value.labels, {})
}

resource "google_compute_global_address" "psc" {
  for_each     = var.psc_addresses
  project      = var.project_id
  name         = coalesce(each.value.name, each.key)
  description  = each.value.description
  address      = try(each.value.address, null)
  address_type = "INTERNAL"
  network      = each.value.network
  purpose      = "PRIVATE_SERVICE_CONNECT"
  # labels       = lookup(var.internal_address_labels, each.key, {})
}

resource "google_compute_global_address" "psa" {
  for_each      = var.psa_addresses
  project       = var.project_id
  name          = coalesce(each.value.name, each.key)
  description   = each.value.description
  address       = each.value.address
  address_type  = "INTERNAL"
  network       = each.value.network
  prefix_length = each.value.prefix_length
  purpose       = "VPC_PEERING"
  # labels       = lookup(var.internal_address_labels, each.key, {})
}

resource "google_compute_address" "ipsec_interconnect" {
  for_each      = var.ipsec_interconnect_addresses
  project       = var.project_id
  name          = coalesce(each.value.name, each.key)
  description   = each.value.description
  address       = each.value.address
  address_type  = "INTERNAL"
  region        = each.value.region
  network       = each.value.network
  prefix_length = each.value.prefix_length
  purpose       = "IPSEC_INTERCONNECT"
}
