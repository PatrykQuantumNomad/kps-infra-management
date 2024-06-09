/**
 * Outputs for VPC
 *
 * Copyright 2023 Translucent Computing Inc.
 */


output "vpc_id" {
  value = module.vpc.id
  description = "Fully qualified network id."
}

output "vpc_name" {
  value = module.vpc.name
  description = "Name of the network."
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
  value       = module.addresses.global_addresses["${var.atlantis_ingress_ip_name}"]
}

output "subnet_secondary_ranges" {
  description = "Secondary IP ranges for Subnets"
  value        = module.vpc.subnet_secondary_ranges
}

output "gke_ingress_ip" {
  description = "IP used by GKE ingress nginx controller."
  value       =  module.addresses.external_addresses["${var.gke_ingress_ip_name}"]
}

output "gke_internal_ingress_ip" {
  description = "IP used by GKE interanl load balancer."
  value       =  module.addresses.internal_addresses["${var.gke_internal_ingress_ip_name}"]
}


output "private_pool_peering_vpc_id" {
  value = module.private_pool_peering_vpc.id
  description = "Fully qualified network id for cloud build private pool VPC."
}

output "private_pool_peering_vpc_name" {
  value = module.private_pool_peering_vpc.name
  description = "Name of the network for cloud build private pool VPC."
}

output "worker_pool_cidr" {
  description = "The IP ranges for the worker pool."
  value = var.private_pool_address_range
}

output "kubert_gke_master_cidr_block" {
  description = "GKE cluster control plan IP range."
  value = var.kubert_gke_master_cidr_block
}
