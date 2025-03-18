/**
 * Outputs for Cloud Build Triggers.
 *
 * Copyright 2025 Translucent Computing Inc.
 */

output "langflow_frontend_image" {
  value = local.langflow_frontend_image
  description = "Langflow frontend image"
}

output "langflow_backend_image" {
  value = local.langflow_backend_image
  description = "Langflow backend image"
}

output "langflow_frontend_uid" {
  value = local.langflow_frontend_uid
  description = "Langflow frontend uid"
}

output "langflow_backend_uid" {
  value = local.langflow_backend_uid
  description = "Langflow backend uid"
}

output "langflow_frontend_gid" {
  value = local.langflow_frontend_gid
  description = "Langflow frontend gid"
}

output "langflow_backend_gid" {
  value = local.langflow_backend_gid
  description = "Langflow backend gid"
}
