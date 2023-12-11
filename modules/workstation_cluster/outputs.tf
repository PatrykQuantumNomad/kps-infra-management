/**
 * Outputs for Workstation Cluster module
 *
 * Copyright 2023 Translucent Computing Inc.
 */

output "cluster_hostname" {
  description = "Cluster hostname."
  value       = var.private_cluster_config != null ? google_workstations_workstation_cluster.cluster.private_cluster_config[0].cluster_hostname : null
}

output "id" {
  description = "Workstation cluster id."
  value       = google_workstations_workstation_cluster.cluster.workstation_cluster_id
}

output "service_attachment_uri" {
  description = "Workstation service attachment URI."
  value       = var.private_cluster_config != null ? google_workstations_workstation_cluster.cluster.private_cluster_config[0].service_attachment_uri : null
}

output "workstation_configs" {
  description = "Workstation configurations."
  value       = google_workstations_workstation_config.configs
}

output "workstations" {
  description = "Workstations."
  value       = google_workstations_workstation.workstations
}
