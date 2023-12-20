/**
 * Outputs for DNS module.
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "dns_keys" {
  description = "DNSKEY and DS records of DNSSEC-signed managed zones."
  value       = try(data.google_dns_keys.dns_keys, null)
}

output "domain" {
  description = "The DNS zone domain."
  value       = local.managed_zone.dns_name
}

output "id" {
  description = "Fully qualified zone id."
  value       = local.managed_zone.id
}

output "name" {
  description = "The DNS zone name."
  value       = local.managed_zone.name
}

output "name_servers" {
  description = "The DNS zone name servers."
  value       = local.managed_zone.name_servers
}

output "zone" {
  description = "DNS zone resource."
  value       = local.managed_zone
}
