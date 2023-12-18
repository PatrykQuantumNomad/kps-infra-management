/**
 * Outputs for AtlantisCompute VM module
 *
 * Copyright 2023 Translucent Computing Inc.
 */


output "atlantis_vm_internal_ip" {
  description = "Atlantis Compute VM main interface internal IP address."
  value       = data.google_compute_instance.atlantis_instance.network_interface[0].network_ip
}

output "atlatnis_vm_mig_id" {
  value       = module.mig.group_manager.id
  description = "Instance group identifier."
}

output "atlantis_vm_id" {
  value       = data.google_compute_instance.atlantis_instance.id
  description = "Instance identifier."
}
