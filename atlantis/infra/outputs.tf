/**
 * Outputs for AtlantisCompute VM module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "atlantis_vm_details" {
  description = "The details of the running instance"
  value       = data.external.instance_details.result
}
