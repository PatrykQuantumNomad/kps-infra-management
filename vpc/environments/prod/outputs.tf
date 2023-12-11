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
