/**
 * Outputs for AtlantisCompute VM module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "atlantis_vm_details" {
  description = "The details of the running instance"
  value = fileexists("${local.filename}") ? jsondecode(file("${local.filename}")) : { "message" = "File not found or not yet created" }

  depends_on = [ null_resource.get_instance_details ]
}
