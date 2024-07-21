/**
 * Outputs for artifact registry module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "id" {
  description = "Fully qualified repository id."
  value       = google_artifact_registry_repository.registry.id
}

output "image_path" {
  description = "Repository path for images."
  value = join("/", [
    "${var.location}-${local.format_string}.pkg.dev",
    var.project_id,
    var.name
  ])
  depends_on = [google_artifact_registry_repository.registry]
}

output "name" {
  description = "Repository name."
  value       = google_artifact_registry_repository.registry.name
}

output "repository" {
  description = "Repository object."
  value       = google_artifact_registry_repository.registry
}
