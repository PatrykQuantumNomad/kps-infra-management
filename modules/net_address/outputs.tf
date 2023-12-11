/**
 * Outputs for Net Address module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "external_addresses" {
  description = "Allocated external addresses."
  value = {
    for address in google_compute_address.external :
    address.name => address
  }
}

output "global_addresses" {
  description = "Allocated global external addresses."
  value = {
    for address in google_compute_global_address.global :
    address.name => address
  }
}

output "internal_addresses" {
  description = "Allocated internal addresses."
  value = {
    for address in google_compute_address.internal :
    address.name => address
  }
}

output "ipsec_interconnect_addresses" {
  description = "Allocated internal addresses for HA VPN over Cloud Interconnect."
  value = {
    for address in google_compute_address.ipsec_interconnect :
    address.name => address
  }
}

output "psa_addresses" {
  description = "Allocated internal addresses for PSA endpoints."
  value = {
    for address in google_compute_global_address.psa :
    address.name => address
  }
}

output "psc_addresses" {
  description = "Allocated internal addresses for PSC endpoints."
  value = {
    for address in google_compute_global_address.psc :
    address.name => address
  }
}
