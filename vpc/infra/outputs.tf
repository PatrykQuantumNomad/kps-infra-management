/**
 * Outputs for VPC
 *
 * Copyright 2023 Translucent Computing Inc.
 */


output "vpc_id" {
  value = module.vpc.id
  description = "Fully qualified network id."
}

output "vpc_subnet_ids" {
  description = "Map of subnet IDs keyed by name."
  value       = module.vpc.subnet_ids
}

output "firewall_default_rules" {
  description = "Default firewall rules."
  value = module.firewall.default_rules
}

output "atlantis_domain" {
  description = "Atlantis domain."
  value       = "${var.atlantis_domain}.${trim(module.dns.domain,".")}"
}

output "atlantis_ip" {
  description = "Atlantis IP."
  value       = module.addresses.global_addresses["${var.ingress_ip_name}"]
}

output "subnet_secondary_ranges" {
  description = "Secondary IP ranges for Subnets"
  value        = module.vpc.subnet_secondary_ranges
}
