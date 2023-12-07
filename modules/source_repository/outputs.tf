/**
 * Outputs for Source repository module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "id" {
  description = "Fully qualified repository id."
  value       = google_sourcerepo_repository.default.id
}

output "name" {
  description = "Repository name."
  value       = google_sourcerepo_repository.default.name
}

output "url" {
  description = "Repository URL."
  value       = google_sourcerepo_repository.default.url
}
